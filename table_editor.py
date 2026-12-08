from PyQt5.QtWidgets import (
    QWidget, QVBoxLayout, QTableView, QPushButton, QMessageBox,
    QHBoxLayout, QDialog, QFormLayout, QDialogButtonBox, QLineEdit, QInputDialog, QHeaderView
)
from PyQt5.QtSql import QSqlDatabase, QSqlTableModel
from PyQt5.QtCore import QDate
import datetime


class TableEditor(QWidget):
    def __init__(self, table_name, on_back):
        super().__init__()
        self.setWindowTitle(f"📄 Таблиця: {table_name}")
        self.table_name = table_name
        self.on_back = on_back

        self.db = QSqlDatabase.addDatabase('QODBC')
        self.db.setDatabaseName(
            "Driver={ODBC Driver 17 for SQL Server};"
            "Server=localhost;"
            "Database=Basic_means;"
            "Trusted_Connection=yes;"
        )
        if not self.db.open():
            QMessageBox.critical(self, "❌ Помилка", "Неможливо підключитися до БД")
            return

        self.model = QSqlTableModel(self, self.db)
        self.model.setTable(self.table_name)
        self.model.select()

        self.view = QTableView()
        self.view.setModel(self.model)
        self.view.setEditTriggers(QTableView.NoEditTriggers)

        # Стилізація заголовків таблиці
        self.view.horizontalHeader().setStyleSheet("""
            QHeaderView::section {
                background-color: #FFDAB9;
                color: black;
                font-weight: bold;
                padding: 6px;
                border: 1px solid #ccc;
            }
        """)
        self.view.horizontalHeader().setSectionResizeMode(QHeaderView.Stretch)

        self.view.verticalHeader().setStyleSheet("""
            QHeaderView::section {
                background-color: #dcdcdc;
                color: #4a4a4a;
                border: 1px solid #aaa;
                padding: 4px;
            }
            QHeaderView::section:hover {
                background-color: #c0c0c0;
            }
        """)
        self.view.verticalHeader().setHighlightSections(False)

        btn_layout = QHBoxLayout()
        self.btn_back = QPushButton("← Назад у меню")
        self.btn_add = QPushButton("➕ Додати")
        self.btn_edit = QPushButton("✏️ Редагувати")
        self.btn_delete = QPushButton("🗑️ Видалити")

        btn_layout.addWidget(self.btn_back)
        btn_layout.addWidget(self.btn_add)
        btn_layout.addWidget(self.btn_edit)
        btn_layout.addWidget(self.btn_delete)

        layout = QVBoxLayout(self)
        layout.addWidget(self.view)
        layout.addLayout(btn_layout)

        self.btn_back.clicked.connect(self.go_back)
        self.btn_add.clicked.connect(self.add_row)
        self.btn_edit.clicked.connect(self.edit_row_by_id)
        self.btn_delete.clicked.connect(self.delete_row_by_id)

        # Стилізація кнопок
        self.setStyleSheet("""
             QLabel {
                font-size: 14px;
                padding-top: 4px;
            }
            QPushButton {
                background-color: #e0e0e0;
                color: black;
                border: 1px solid #bbb;
                padding: 8px 14px;
                font-size: 14px;
                border-radius: 6px;
            }
            QPushButton:hover {
                background-color: #00FF7F;
            }
            QPushButton:pressed {
                background-color: #c0c0c0;
            }
            QDialogButtonBox QPushButton {
                background-color: #4CAF50;
                color: black;
                border-radius: 6px;
                padding: 6px 12px;
                min-width: 80px;
            }
        """)

        self.btn_back.setStyleSheet("background-color: #87CEEB;")  # Синій
        self.btn_add.setStyleSheet("background-color: #4CAF50;")  # Зелений
        self.btn_edit.setStyleSheet("background-color: #FFC107;")  # Жовтий
        self.btn_delete.setStyleSheet("background-color: #F44336;")  # Червоний

    def go_back(self):
        self.on_back()

    def get_primary_key_column(self):
        record = self.model.record()
        for i in range(record.count()):
            if record.field(i).name().lower().startswith("id"):
                return record.field(i).name()
        return record.field(0).name()

    def get_row_by_pk(self, pk_value):
        pk_column = self.get_primary_key_column()
        for row in range(self.model.rowCount()):
            index = self.model.index(row, self.model.record().indexOf(pk_column))
            if str(index.data()) == str(pk_value):
                return row
        return None

    def add_row(self):
        dialog = AddEditDialog(self.model)
        if dialog.exec_():
            self.model.select()

    def edit_row_by_id(self):
        pk_column = self.get_primary_key_column()
        pk_value, ok = QInputDialog.getText(self, "Редагування", f"Введіть значення {pk_column} для редагування:")
        if not ok or not pk_value.strip():
            return
        row = self.get_row_by_pk(pk_value)
        if row is None:
            QMessageBox.warning(self, "⚠️", f"Запис з {pk_column} = {pk_value} не знайдено.")
            return
        dialog = AddEditDialog(self.model, row)
        if dialog.exec_():
            self.model.select()

    def delete_row_by_id(self):
        pk_column = self.get_primary_key_column()
        pk_value, ok = QInputDialog.getText(self, "Видалення", f"Введіть значення {pk_column} для видалення:")
        if not ok or not pk_value.strip():
            return
        row = self.get_row_by_pk(pk_value)
        if row is None:
            QMessageBox.warning(self, "⚠️", f"Запис з {pk_column} = {pk_value} не знайдено.")
            return
        confirm = QMessageBox.question(self, "Підтвердження",
                                       f"Ви точно хочете видалити запис з {pk_column} = {pk_value}?",
                                       QMessageBox.Yes | QMessageBox.No)
        if confirm == QMessageBox.Yes:
            self.model.removeRow(row)
            self.model.submitAll()
            self.model.select()
            QMessageBox.information(self, "✅ Успіх", "Запис успішно видалено.")


class AddEditDialog(QDialog):
    def __init__(self, model, row=None):
        super().__init__()
        self.setWindowTitle("Форма введення даних")
        self.model = model
        self.row = row

        self.layout = QFormLayout(self)
        self.inputs = []


        self.setStyleSheet("""
            QDialog {
                background-color: #f9f9f9;
                border: 1px solid #ccc;
                border-radius: 10px;
            }
            QLineEdit {
                padding: 6px;
                border: 1px solid #ccc;
                border-radius: 6px;
                font-size: 14px;
            }
            QLabel {
                font-size: 14px;
                margin-bottom: 4px;
            }
            QDialogButtonBox QPushButton {
                background-color: #4CAF50;
                color: black;
                border-radius: 6px;
                padding: 6px 12px;
                min-width: 80px;
            }
            QDialogButtonBox QPushButton:hover {
                background-color: #00FF7F;
            }
        """)

        record = model.record(row) if row is not None else model.record()
        for i in range(record.count()):
            field = record.field(i)
            name = field.name()

            if field.isAutoValue():
                continue

            line = QLineEdit()
            if row is not None:
                val = record.value(i)
                if isinstance(val, QDate):
                    # Перетворення QDate → строка у форматі дд.мм.рррр
                    line.setText(val.toString("dd.MM.yyyy"))
                elif isinstance(val, (datetime.date, datetime.datetime)):
                    line.setText(val.strftime("%d.%m.%Y"))
                elif val is not None:
                    line.setText(str(val))

            self.layout.addRow(name, line)
            self.inputs.append((name, line))

        self.buttons = QDialogButtonBox(QDialogButtonBox.Ok | QDialogButtonBox.Cancel)
        self.buttons.accepted.connect(self.accepted)
        self.buttons.rejected.connect(self.reject)
        self.layout.addWidget(self.buttons)

    def accepted(self):
        if self.row is None:
            self.model.insertRow(self.model.rowCount())
            self.row = self.model.rowCount() - 1

        for name, line in self.inputs:
            val = line.text().strip()
            field = self.model.record().field(name)
            index = self.model.index(self.row, self.model.record().indexOf(name))

            if not val:
                self.model.setData(index, None)
                continue

            try:
                field_type = field.type()
                if field_type == 14 or "date" in name.lower():
                    # Перетворення формату дд.мм.рррр у YYYY-MM-DD
                    parsed = datetime.datetime.strptime(val, "%d.%m.%Y").strftime("%Y-%m-%d")
                    self.model.setData(index, parsed)
                elif field_type in (2, 3, 4):  # Int, UInt, LongLong
                    self.model.setData(index, int(val))
                elif field_type in (6, 7):  # Float, Double
                    self.model.setData(index, float(val.replace(',', '.')))
                else:
                    self.model.setData(index, val)
            except Exception as e:
                QMessageBox.warning(self, "⚠️ Невірне значення", f"Помилка в полі '{name}': {e}")
                return

        if not self.model.submitAll():
            QMessageBox.critical(self, "❌ Помилка", f"Не вдалося зберегти зміни:\n{self.model.lastError().text()}")
            self.model.revertAll()
            return

        QMessageBox.information(self, "✅ Успіх", "Дані успішно збережено.")
        self.accept()
