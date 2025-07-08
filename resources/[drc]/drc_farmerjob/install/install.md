INSTALL QUIDE

1. Download all dependencies!
    Dependencies:
    ox_lib | https://github.com/overextended/ox_lib
    es_extended / qb-core
    qtarget / qb-target / ox_target
    drc_farmerprops from keymaster


2. Add experience system to your server
    Use this insert in your database!



CREATE TABLE IF NOT EXISTS `drc_farmerjob` (
  `identifier` varchar(255) NOT NULL,
  `experience` varchar(255) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;



3. Add this if you want to require job IF USE ESX !



INSERT INTO `addon_account` (name, label, shared) VALUES
	('society_farmer', 'farmer', 1)
;

INSERT INTO `addon_inventory` (name, label, shared) VALUES
	('society_farmer', 'farmer', 1)
;

INSERT INTO `datastore` (name, label, shared) VALUES
	('society_farmer', 'farmer', 1)
;

INSERT INTO `jobs` (name, label) VALUES
	('farmer', 'farmer')
;

INSERT INTO `job_grades` (job_name, grade, name, label, salary, skin_male, skin_female) VALUES
	('farmer',0,'worker','Worker',120,'{}','{}')
;


 IF U USING QB CORE USE THIS !

    qb-core > shared.lua
    ['farmer'] = {
        label = 'Farmer',
        defaultDuty = true,
        offDutyPay = false,
        grades = {
            ['0'] = {
                name = 'Worker',
                payment = 50
            },
        },
    },


4. add ensure drc_farmer into your server.cfg (make sure to start it after ox_lib and your target system!)

5. Enjoy your new farmer job script from DRC SCRIPTS!
