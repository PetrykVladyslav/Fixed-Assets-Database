import random
import faker
from datetime import datetime, timedelta

fake = faker.Faker('uk_UA')

NUM_RECORDS = 1000  # Кількість записів для більшості таблиць
NUM_TYPES = 1000  # Кількість типів основних засобів


def random_date(start_year=2000, end_year=2024):
    """Генерує випадкову дату між заданими роками"""
    start_date = datetime(start_year, 1, 1)
    end_date = datetime(end_year, 12, 31)
    return fake.date_between(start_date=start_date, end_date=end_date)


def to_sql_date(date):
    """Перетворює дату у SQL-формат"""
    return date.strftime('%Y-%m-%d')


def sql_str(value):
    """Додає N' перед текстовим значенням та екранує апострофи"""
    return f"N'{value.replace("'", "''")}'"


# Генерація 1000 типів основних засобів
def generate_asset_types():
    base_types = [
        (1, 'Будівля', 2.5),
        (2, 'Верстат', 10.0),
        (3, 'Автомобіль', 20.0),
        (4, 'Кран', 8.0),
        (5, 'Конвеєр', 12.0),
        (6, 'Меблі', 15.0),
        (7, 'Механізм', 30.0),
        (8, 'Сервер', 25.0),
        (9, 'Офісне обладнання', 18.0),
        (10, 'Генератор', 5.0),
    ]

    # Додаткові категорії для генерації більшої кількості типів
    categories = {
        'Будівля': ['Адміністративна', 'Виробнича', 'Складська', 'Лабораторія', 'Гараж'],
        'Обладнання': ['Металообробне', 'Деревообробне', 'Текстильне', 'Хімічне', 'Електронне'],
        'Транспорт': ['Вантажний', 'Пасажирський', 'Спеціальний', 'Підйомний', 'Будівельний'],
        'Електроніка': ['Обчислювальна', 'Комунікаційна', 'Вимірювальна', 'Медична', 'Наукова'],
        'Інструмент': ['Ручний', 'Електричний', 'Пневматичний', 'Гідравлічний', 'Вимірювальний']
    }

    types = base_types.copy()

    for i in range(len(base_types) + 1, NUM_TYPES + 1):
        category = random.choice(list(categories.keys()))
        subcategory = random.choice(categories[category])
        name = f"{subcategory} {category} {i}"
        # Відсоток амортизації від 1% до 30%
        amortization = round(random.uniform(1.0, 30.0), 2)
        types.append((i, name, amortization))

    return types


types_main_means = generate_asset_types()

# Генерація провайдерів
providers = []
provider_sql_rows = []

for i in range(1, NUM_RECORDS + 1):
    name = fake.company()
    contact_info = fake.phone_number()
    address = fake.address().replace('\n', ', ')
    providers.append((i, name, contact_info, address))
    provider_sql_rows.append(f"({i}, {sql_str(name)}, {sql_str(contact_info)}, {sql_str(address)})")

provider_sql = "INSERT INTO Providers (ID_provider, name, contact_info, address) VALUES\n" + ",\n".join(
    provider_sql_rows) + ";"


# Генерація матеріально відповідальних осіб
def generate_responsible_persons():
    responsible_persons = []
    for i in range(1, NUM_RECORDS + 1):
        date_start_work = random_date(2010, 2020)
        if random.random() < 0.3:  # 30% ймовірність мати дату закінчення
            date_end_work = date_start_work + timedelta(days=random.randint(365, 365 * 5))
        else:
            date_end_work = None

        responsible_persons.append((
            i,
            fake.last_name(),
            fake.first_name(),
            fake.middle_name(),
            date_start_work,
            date_end_work
        ))
    return responsible_persons


responsible_persons = generate_responsible_persons()


# Генерація основних засобів
def generate_main_means():
    main_means = []
    for i in range(1, NUM_RECORDS + 1):
        type_id = random.randint(1, NUM_TYPES)
        resp_person_id = random.randint(1, NUM_RECORDS)
        provider_id = random.randint(1, NUM_RECORDS)

        type_name = next((t[1] for t in types_main_means if t[0] == type_id), "Невідомий тип")
        name = f"{type_name}"
        date_purchase = random_date(2015, 2022)
        date_income = date_purchase + timedelta(days=random.randint(1, 30))

        main_means.append((
            i,
            type_id,
            resp_person_id,
            provider_id,
            name,
            date_purchase,
            round(random.uniform(5000, 500000), 2),
            fake.city(),
            date_income
        ))
    return main_means


main_means = generate_main_means()


# Генерація історії відповідальності
def generate_history_responsibility():
    history = []
    for i in range(1, NUM_RECORDS + 1):
        means = main_means[i - 1]
        resp_person_id = means[2]
        resp_person = next((p for p in responsible_persons if p[0] == resp_person_id), None)

        if resp_person:
            date_start = resp_person[4]
            date_end = resp_person[5] if random.random() < 0.3 else None
            history.append((i, means[0], resp_person_id, date_start, date_end))

    return history


history_responsibility = generate_history_responsibility()


# Генерація звітів
def generate_reports():
    report_types = ['Фінансовий', 'Оцінка майна', 'Інвентаризаційний', 'Аудиторський', 'Податковий']
    reports = []
    for i in range(1, NUM_RECORDS + 1):
        means = main_means[i - 1]
        reports.append((
            i,
            random_date(2018, 2024),
            random.choice(report_types),
            means[4]  # name з Main_means
        ))
    return reports


reports = generate_reports()

# Генерація деталей звітів
details_report = [(i, main_means[i - 1][0], reports[i - 1][0]) for i in range(1, NUM_RECORDS + 1)]

# Генерація амортизації
amortization = []
for i in range(1, NUM_RECORDS + 1):
    means = main_means[i - 1]
    amortization.append((
        i,
        means[0],  # ID_means
        means[1],  # ID_type
        round(random.uniform(1, 30), 2),  # amortization_percent
        random_date(2019, 2024),  # date_accrual
        round(random.uniform(5000, means[6] * 0.7), 2)  # value_residual (не більше 70% від початкової вартості)
    ))

# Генерація відповідальності у звітах
responsibility_details_in_report = [(i, reports[i - 1][0], main_means[i - 1][2]) for i in range(1, NUM_RECORDS + 1)]

# Генерація технічного обслуговування
maintenance_descriptions = [
    "Заміна мастила", "Плановий техогляд", "Ремонт гальмівної системи",
    "Чистка системи охолодження", "Заміна фільтрів", "Перевірка електропроводки",
    "Налаштування устаткування", "Заміна ременя приводу", "Оновлення ПЗ", "Ремонт двигуна"
]

maintenance_sql_rows = []
for i in range(1, NUM_RECORDS + 1):
    id_means = random.randint(1, NUM_RECORDS)
    date = random_date(2020, 2024)
    desc = random.choice(maintenance_descriptions)
    cost = round(random.uniform(100.00, 10000.00), 2)
    maintenance_sql_rows.append(f"({id_means}, '{to_sql_date(date)}', {sql_str(desc)}, {cost})")

maintenance_sql = "INSERT INTO Maintenance (ID_means, maintenance_date, description, cost) VALUES\n" + ",\n".join(
    maintenance_sql_rows) + ";"

# Генерація перевірок
inspection_results = [
    "Відповідає нормам", "Потребує ремонту", "Потребує заміни",
    "Без зауважень", "Не відповідає стандартам", "Умовино придатний"
]

inspection_sql_rows = []
for i in range(1, NUM_RECORDS + 1):
    id_means = random.randint(1, NUM_RECORDS)
    date = random_date(2021, 2024)
    inspector = fake.name()
    result = random.choice(inspection_results)
    inspection_sql_rows.append(f"({id_means}, '{to_sql_date(date)}', {sql_str(inspector)}, {sql_str(result)})")

inspection_sql = "INSERT INTO Inspection (ID_means, inspection_date, inspector_name, inspection_result) VALUES\n" + ",\n".join(
    inspection_sql_rows) + ";"

# Запис у файл
with open("INSERT_new2.sql", "w", encoding="utf-8") as f:
    # Type_main_means
    f.write("INSERT INTO Type_main_means (ID_type, name_type, standart_amortization_percent) VALUES\n")
    f.write(",\n".join(f"({t[0]}, {sql_str(t[1])}, {t[2]})" for t in types_main_means) + ";\n\n")

    # Materially_responsible_person
    f.write(
        "INSERT INTO Materially_responsible_person (ID_mat_respons_person, surname, first_name, patronymic, date_start_work, date_end_work) VALUES\n")
    f.write(",\n".join(
        f"({p[0]}, {sql_str(p[1])}, {sql_str(p[2])}, {sql_str(p[3])}, '{to_sql_date(p[4])}', {f"'{to_sql_date(p[5])}'" if p[5] else 'NULL'})"
        for p in responsible_persons
    ) + ";\n\n")

    # Providers (вже згенеровано раніше)
    f.write(provider_sql + "\n\n")

    # Main_means
    f.write(
        "INSERT INTO Main_means (ID_means, ID_type, ID_mat_respons_person, ID_provider, name, date_purchase, prise, place_installation, date_income) VALUES\n")
    f.write(",\n".join(
        f"({m[0]}, {m[1]}, {m[2]}, {m[3]}, {sql_str(m[4])}, '{to_sql_date(m[5])}', {m[6]}, {sql_str(m[7])}, '{to_sql_date(m[8])}')"
        for m in main_means
    ) + ";\n\n")

    # Інші таблиці...
    # History_responsibility
    f.write(
        "INSERT INTO History_responsibility (ID_history, ID_means, ID_mat_respons_person, date_start, date_end) VALUES\n")
    f.write(",\n".join(
        f"({h[0]}, {h[1]}, {h[2]}, '{to_sql_date(h[3])}', {f"'{to_sql_date(h[4])}'" if h[4] else 'NULL'})"
        for h in history_responsibility
    ) + ";\n\n")

    # Reports
    f.write("INSERT INTO Reports (ID_report, date_creation, report_type, report_object) VALUES\n")
    f.write(",\n".join(
        f"({r[0]}, '{to_sql_date(r[1])}', {sql_str(r[2])}, {sql_str(r[3])})"
        for r in reports
    ) + ";\n\n")

    # Details_report
    f.write("INSERT INTO Details_report (ID_report_details, ID_means, ID_report) VALUES\n")
    f.write(",\n".join(f"({d[0]}, {d[1]}, {d[2]})" for d in details_report) + ";\n\n")

    # Amortization
    f.write(
        "INSERT INTO Amortization (ID_amortization, ID_means, ID_type, amortization_percent, date_accrual, value_residual) VALUES\n")
    f.write(",\n".join(
        f"({a[0]}, {a[1]}, {a[2]}, {a[3]}, '{to_sql_date(a[4])}', {a[5]})"
        for a in amortization
    ) + ";\n\n")

    # Responsibility_details_in_report
    f.write(
        "INSERT INTO Responsibility_details_in_report (ID_detail_respons, ID_report, ID_mat_respons_person) VALUES\n")
    f.write(",\n".join(f"({r[0]}, {r[1]}, {r[2]})" for r in responsibility_details_in_report) + ";\n\n")

    # Maintenance
    f.write(maintenance_sql + "\n\n")

    # Inspection
    f.write(inspection_sql + "\n")

print("✅ Файл INSERT_new.sql успішно створено з 1000 записів у кожній таблиці (окрім Type_main_means - 1,000 записів)!")