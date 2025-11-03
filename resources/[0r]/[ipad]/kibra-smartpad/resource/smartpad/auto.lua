Resmon = exports["0r_lib"]:GetCoreObject()


MySQL.ready(function()
    MySQL.query([[
        CREATE TABLE IF NOT EXISTS kibra_smartpad_tablets (
            id INT(11) NOT NULL AUTO_INCREMENT,
            serialnumber TEXT NOT NULL DEFAULT '1123',
            owner VARCHAR(255) DEFAULT NULL,
            data LONGTEXT NOT NULL DEFAULT '[]',
            notifications LONGTEXT NOT NULL DEFAULT '[]',
            gallery LONGTEXT NOT NULL DEFAULT '[]',
            albums TEXT NOT NULL DEFAULT '[]',
            email TEXT NOT NULL,
            PRIMARY KEY (id)
        )
    ]])

    MySQL.query([[
        CREATE TABLE IF NOT EXISTS kibra_smartpad_allergies (
            id INT(11) NOT NULL AUTO_INCREMENT,
            citizen_id VARCHAR(64) DEFAULT NULL,
            drug_name VARCHAR(100) DEFAULT NULL,
            created_at DATETIME DEFAULT CURRENT_TIMESTAMP,
            PRIMARY KEY (id)
        )
    ]])

    MySQL.query([[
        CREATE TABLE IF NOT EXISTS kibra_smartpad_crime_records (
            id INT(11) NOT NULL AUTO_INCREMENT,
            offenders LONGTEXT NOT NULL DEFAULT '[]',
            crime_id TEXT NOT NULL,
            date TEXT NOT NULL,
            officer_name VARCHAR(100) NOT NULL,
            officer_id VARCHAR(50) DEFAULT NULL,
            articles TEXT NOT NULL,
            description TEXT DEFAULT NULL,
            location VARCHAR(255) DEFAULT NULL,
            fine_amount INT(11) DEFAULT 0,
            jail_time INT(11) DEFAULT 0,
            created_at VARCHAR(255) NOT NULL,
            media LONGTEXT NOT NULL DEFAULT '[]',
            witnesses TEXT NOT NULL,
            vehicle_data LONGTEXT NOT NULL DEFAULT '[]',
            status INT(11) NOT NULL DEFAULT 0,
            approved_by TEXT NOT NULL,
            reason TEXT DEFAULT NULL,
            casedate TEXT NOT NULL,
            lawyer TEXT NOT NULL,
            timeline TEXT NOT NULL DEFAULT '[]',
            PRIMARY KEY (id)
        )
    ]])

    MySQL.query([[
        CREATE TABLE IF NOT EXISTS kibra_smartpad_newsapplications (
            id INT(11) NOT NULL AUTO_INCREMENT,
            name TEXT NOT NULL,
            age INT(11) NOT NULL,
            role TEXT NOT NULL,
            experience TEXT NOT NULL,
            motivation TEXT NOT NULL,
            cid VARCHAR(255) NOT NULL,
            PRIMARY KEY (id)
        ) ENGINE=InnoDB DEFAULT CHARSET=utf8 COLLATE=utf8_general_ci;
    ]])


    MySQL.query([[
        CREATE TABLE IF NOT EXISTS kibra_smartpad_news (
            id INT(11) NOT NULL AUTO_INCREMENT,
            code TEXT NOT NULL,
            data TEXT NOT NULL DEFAULT '[]',
            author TEXT NOT NULL DEFAULT '[]',
            media TEXT NOT NULL DEFAULT '[]',
            category TEXT NOT NULL,
            tags TEXT NOT NULL,
            status INT(11) NOT NULL,
            timestamp FLOAT NOT NULL DEFAULT 0,
            comments TEXT NOT NULL DEFAULT '[]',
            likes FLOAT NOT NULL DEFAULT 0,
            PRIMARY KEY (id)
        ) ENGINE=InnoDB DEFAULT CHARSET=utf8 COLLATE=utf8_general_ci AUTO_INCREMENT=5;
    ]])


    MySQL.query([[
        CREATE TABLE IF NOT EXISTS kibra_smartpad_court_hearings (
            id INT(11) NOT NULL AUTO_INCREMENT,
            case_id VARCHAR(50) NOT NULL,
            date DATE NOT NULL,
            time TIME NOT NULL,
            assigned_judge VARCHAR(100) NOT NULL,
            courtroom TEXT NOT NULL DEFAULT '[]',
            notes TEXT DEFAULT NULL,
            created_at TEXT NOT NULL DEFAULT (CURRENT_TIMESTAMP),
            PRIMARY KEY (id)
        )
    ]])



    MySQL.query([[
        CREATE TABLE IF NOT EXISTS kibra_smartpad_doctor_notes (
            id INT(11) NOT NULL AUTO_INCREMENT,
            citizen_id VARCHAR(64) DEFAULT NULL,
            doctor_name VARCHAR(100) DEFAULT NULL,
            note TEXT DEFAULT NULL,
            created_at TEXT DEFAULT NULL,
            PRIMARY KEY (id)
        )
    ]])

    MySQL.query([[
        CREATE TABLE IF NOT EXISTS kibra_smartpad_invoices (
            id INT(11) NOT NULL AUTO_INCREMENT,
            ikey TEXT NOT NULL,
            owner VARCHAR(255) NOT NULL,
            date TEXT NOT NULL,
            duedate TEXT NOT NULL,
            content TEXT NOT NULL DEFAULT '[]',
            totalamount FLOAT NOT NULL DEFAULT 0,
            status INT(11) NOT NULL DEFAULT 0,
            notes LONGTEXT NOT NULL,
            job TEXT NOT NULL,
            PRIMARY KEY (id)
        )
    ]])

    MySQL.query([[
        CREATE TABLE IF NOT EXISTS kibra_smartpad_mails (
            id INT(11) NOT NULL AUTO_INCREMENT,
            receiver TEXT NOT NULL,
            from_name TEXT NOT NULL,
            data LONGTEXT NOT NULL DEFAULT '[]',
            `from` TEXT NOT NULL,
            type INT(11) NOT NULL DEFAULT 0,
            date TEXT NOT NULL,
            PRIMARY KEY (id)
        )
    ]])

    MySQL.query([[
        CREATE TABLE IF NOT EXISTS kibra_smartpad_mdt_announcements (
            id INT(11) NOT NULL AUTO_INCREMENT,
            title VARCHAR(100) NOT NULL,
            message TEXT NOT NULL,
            announcement_type ENUM('General','Emergency','Warning','Info') DEFAULT 'General',
            created_at TEXT NOT NULL,
            created_by VARCHAR(100) NOT NULL,
            PRIMARY KEY (id)
        )
    ]])

    MySQL.query([[
        CREATE TABLE IF NOT EXISTS kibra_smartpad_mdt_history (
            id INT(11) NOT NULL AUTO_INCREMENT,
            created_by VARCHAR(255) NOT NULL,
            transaction TEXT NOT NULL,
            casenumber TEXT NOT NULL,
            date TEXT NOT NULL,
            PRIMARY KEY (id)
        )
    ]])

    MySQL.query([[
        CREATE TABLE IF NOT EXISTS kibra_smartpad_treatments (
            id INT(11) NOT NULL AUTO_INCREMENT,
            patient_id VARCHAR(64) DEFAULT NULL,
            drug VARCHAR(100) DEFAULT NULL,
            responsible VARCHAR(100) DEFAULT NULL,
            date VARCHAR(100) DEFAULT NULL,
            PRIMARY KEY (id)
        )
    ]])

    MySQL.query([[
        CREATE TABLE IF NOT EXISTS kibra_smartpad_vehicle_crimes (
            id INT(11) NOT NULL AUTO_INCREMENT,
            case_id VARCHAR(255) NOT NULL,
            cars LONGTEXT NOT NULL DEFAULT '[]',
            dname VARCHAR(255) NOT NULL,
            fine_amount FLOAT NOT NULL DEFAULT 0,
            crimes LONGTEXT NOT NULL DEFAULT '[]',
            date TEXT NOT NULL,
            location VARCHAR(255) DEFAULT NULL,
            officer_id VARCHAR(50) DEFAULT NULL,
            officer_name VARCHAR(100) DEFAULT NULL,
            notes TEXT DEFAULT NULL,
            media LONGTEXT DEFAULT NULL,
            vehicle_data LONGTEXT NOT NULL DEFAULT '[]',
            PRIMARY KEY (id)
        )
    ]])

    MySQL.query([[
        CREATE TABLE IF NOT EXISTS kibra_smartpad_wanted_people (
            id INT(11) NOT NULL AUTO_INCREMENT,
            cid TEXT NOT NULL,
            first_name VARCHAR(50) NOT NULL,
            last_name VARCHAR(50) NOT NULL,
            crime_description TEXT NOT NULL,
            wanted_since TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP,
            last_seen_location VARCHAR(255) DEFAULT NULL,
            danger_level ENUM('Low','Medium','High') DEFAULT 'Low',
            added_by VARCHAR(100) NOT NULL,
            medias TEXT NOT NULL DEFAULT '[]',
            PRIMARY KEY (id)
        )
    ]])

    MySQL.query([[
        CREATE TABLE IF NOT EXISTS kibra_smartpad_wanted_vehicles (
            id INT(11) NOT NULL AUTO_INCREMENT,
            plate VARCHAR(10) NOT NULL,
            model VARCHAR(100) NOT NULL,
            modellabel VARCHAR(255) NOT NULL,
            color VARCHAR(50) DEFAULT NULL,
            last_seen_location VARCHAR(255) DEFAULT NULL,
            wanted_since TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP,
            danger_level ENUM('Low','Medium','High') DEFAULT 'Low',
            reason TEXT NOT NULL,
            added_by VARCHAR(100) NOT NULL,
            medias TEXT NOT NULL DEFAULT '[]',
            status INT(11) DEFAULT 1,
            approved_by TEXT NOT NULL,
            PRIMARY KEY (id)
        )
    ]])

    MySQL.query([[
        CREATE TABLE IF NOT EXISTS kibra_smartpad_weapon_licenses (
            id INT(11) NOT NULL AUTO_INCREMENT,
            citizen_id TEXT NOT NULL,
            playername VARCHAR(50) NOT NULL,
            dob DATE NOT NULL,
            license_number VARCHAR(50) NOT NULL,
            weapon_type VARCHAR(100) NOT NULL,
            expiration_date DATE NOT NULL,
            status ENUM('Active','Suspended','Revoked') DEFAULT 'Active',
            issued_by VARCHAR(100) NOT NULL,
            PRIMARY KEY (id)
        )
    ]])

    MySQL.query([[
        CREATE TABLE IF NOT EXISTS kibra_smartpad_resmoncloud (
            id INT(11) NOT NULL AUTO_INCREMENT,
            devices TEXT NOT NULL DEFAULT '[]',
            owner TEXT NOT NULL,
            firstname TEXT NOT NULL,
            lastname TEXT NOT NULL,
            birthdate TEXT NOT NULL,
            password TEXT NOT NULL,
            mail VARCHAR(255) NOT NULL,
            PRIMARY KEY (id)
        )
    ]])
end)
