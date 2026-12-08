import sys
from PyQt5.QtWidgets import (
    QApplication, QWidget, QListWidget, QVBoxLayout, QLabel,
    QStackedLayout, QMessageBox, QHBoxLayout
)
from PyQt5.QtGui import QFont, QPalette, QColor
import pyodbc
from table_editor import TableEditor

CONN_STR = (
    "Driver={ODBC Driver 17 for SQL Server};"
    "Server=localhost;"
    "Database=Basic_means;"
    "Trusted_Connection=yes;"
)

class MainWindow(QWidget):
    def __init__(self):
        super().__init__()
        self.setWindowTitle("Управління основними фондами підприємства")
        self.resize(900, 600)

        # Основний стек
        self.stack = QStackedLayout()
        self.setLayout(self.stack)

        # Головне меню
        self.menu_widget = QWidget()
        self.menu_layout = QVBoxLayout(self.menu_widget)

        # Назва секції
        self.label = QLabel("📊 Оберіть таблицю для перегляду або редагування:")
        self.label.setFont(QFont("Segoe UI", 16))
        self.menu_layout.addWidget(self.label)

        # Список таблиць
        self.table_list = QListWidget()
        self.table_list.setFont(QFont("Segoe UI", 12))
        self.table_list.itemActivated.connect(self.open_table)
        self.menu_layout.addWidget(self.table_list)

        # Стилізація меню
        self.setStyleSheet("""
            QListWidget {
                background-color: #f0f0f0;
                border: 1px solid #ccc;
            }
            QListWidget::item {
                padding: 10px;
            }
            QListWidget::item:selected {
                background-color: #43a047;
                color: white;
            }
            QLabel {
                color: #2e3d49;
                padding-bottom: 10px;
            }
        """)

        # Додавання до стеку
        self.stack.addWidget(self.menu_widget)

        # Завантаження таблиць з бази
        self.load_tables()

    def load_tables(self):
        try:
            conn = pyodbc.connect(CONN_STR)
            cursor = conn.cursor()
            cursor.execute("""
                SELECT TABLE_NAME
                FROM INFORMATION_SCHEMA.TABLES
                WHERE TABLE_TYPE = 'BASE TABLE'
            """)
            tables = cursor.fetchall()
            for table in tables:
                self.table_list.addItem(f"📁 {table[0]}")
            conn.close()
        except Exception as e:
            QMessageBox.critical(self, "Помилка підключення", str(e))

    def open_table(self, item):
        # Видаляємо іконку папки з назви
        table_name = item.text().replace("📁 ", "")
        self.editor = TableEditor(table_name, on_back=self.show_main_menu)
        self.stack.addWidget(self.editor)
        self.stack.setCurrentWidget(self.editor)
        self.setWindowTitle(f"📄 Таблиця: {table_name}")

    def show_main_menu(self):
        self.stack.setCurrentWidget(self.menu_widget)
        self.setWindowTitle("Управління основними фондами підприємства")


if __name__ == "__main__":
    app = QApplication(sys.argv)

    # Глобальні кольори
    palette = QPalette()
    palette.setColor(QPalette.Window, QColor("#ffffff"))
    palette.setColor(QPalette.Base, QColor("#f8f8f8"))
    palette.setColor(QPalette.Button, QColor("#2196f3"))
    palette.setColor(QPalette.ButtonText, QColor("#ffffff"))
    palette.setColor(QPalette.Highlight, QColor("#43a047"))
    palette.setColor(QPalette.HighlightedText, QColor("#ffffff"))
    app.setPalette(palette)

    win = MainWindow()
    win.show()
    sys.exit(app.exec_())
