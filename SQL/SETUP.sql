CREATE TABLE Type_main_means (
    ID_type INT PRIMARY KEY,
    name_type NVARCHAR(50) NOT NULL UNIQUE,
    standart_amortization_percent DECIMAL(5, 2) NOT NULL
);

CREATE TABLE Materially_responsible_person (
    ID_mat_respons_person INT PRIMARY KEY,
    surname NVARCHAR(50) NOT NULL,
    first_name NVARCHAR(50) NOT NULL,
    patronymic NVARCHAR(50),
    date_start_work DATE NOT NULL,
    date_end_work DATE
);

CREATE TABLE Providers (
    ID_provider INT PRIMARY KEY,
    name NVARCHAR(100) NOT NULL,
    contact_info NVARCHAR(150),
    address NVARCHAR(150)
);

CREATE TABLE Main_means (
    ID_means INT PRIMARY KEY,
    ID_type INT FOREIGN KEY REFERENCES Type_main_means(ID_type),
    ID_mat_respons_person INT FOREIGN KEY REFERENCES Materially_responsible_person(ID_mat_respons_person),
	ID_provider INT FOREIGN KEY REFERENCES Providers(ID_provider),
    name NVARCHAR(100) NOT NULL,
    date_purchase DATE NOT NULL,
    prise DECIMAL(18, 2) NOT NULL,
	place_installation NVARCHAR(100),
    date_income DATE NOT NULL
);

CREATE TABLE History_responsibility (
    ID_history INT PRIMARY KEY,
    ID_means INT FOREIGN KEY REFERENCES Main_means(ID_means),
    ID_mat_respons_person INT FOREIGN KEY REFERENCES Materially_responsible_person(ID_mat_respons_person),
    date_start DATE NOT NULL,
    date_end DATE
);

CREATE TABLE Reports (
    ID_report INT PRIMARY KEY,
    date_creation DATE NOT NULL,
    report_type NVARCHAR(50),
    report_object NVARCHAR(50)
);

CREATE TABLE Details_report (
    ID_report_details INT PRIMARY KEY,
    ID_means INT FOREIGN KEY REFERENCES Main_means(ID_means),
    ID_report INT FOREIGN KEY REFERENCES Reports(ID_report)
);

CREATE TABLE Amortization (
    ID_amortization INT PRIMARY KEY,
    ID_means INT FOREIGN KEY REFERENCES Main_means(ID_means),
    ID_type INT FOREIGN KEY REFERENCES Type_main_means(ID_type),
    amortization_percent DECIMAL(5, 2) NOT NULL,
    date_accrual DATE NOT NULL,
	value_residual DECIMAL(18, 2) NOT NULL
);

CREATE TABLE Responsibility_details_in_report (
    ID_detail_respons INT PRIMARY KEY,
    ID_report INT FOREIGN KEY REFERENCES Reports(ID_report),
	ID_mat_respons_person INT FOREIGN KEY REFERENCES Materially_responsible_person(ID_mat_respons_person)
);

CREATE TABLE Maintenance (
    ID_maintenance INT PRIMARY KEY IDENTITY,
    ID_means INT FOREIGN KEY REFERENCES Main_means(ID_means),
    maintenance_date DATE NOT NULL,
    description NVARCHAR(200),
    cost DECIMAL(10, 2)
);

CREATE TABLE Inspection (
    ID_inspection INT PRIMARY KEY IDENTITY,
    ID_means INT FOREIGN KEY REFERENCES Main_means(ID_means),
    inspection_date DATE NOT NULL,
    inspector_name NVARCHAR(100),
    inspection_result NVARCHAR(200)
);