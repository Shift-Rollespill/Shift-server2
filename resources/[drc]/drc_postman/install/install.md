INSTALL QUIDE

1. Download all dependencies!
    Dependencies:
    ox_lib | https://github.com/overextended/ox_lib
    es_extended / qb-core
    qtarget / qb-target / ox_target

3. Add this if you want to require job IF USE ESX !


INSERT INTO `addon_account` (name, label, shared) VALUES
	('society_postman', 'postman', 1)
;

INSERT INTO `addon_inventory` (name, label, shared) VALUES
	('society_postman', 'postman', 1)
;

INSERT INTO `datastore` (name, label, shared) VALUES
	('society_postman', 'postman', 1)
;

INSERT INTO `jobs` (name, label) VALUES
	('postman', 'postman')
;

INSERT INTO `job_grades` (job_name, grade, name, label, salary, skin_male, skin_female) VALUES
	('postman',0,'worker','Worker',120,'{}','{}')
;


 IF U USING QB CORE USE THIS !

    qb-core > shared.lua
    ['postman'] = {
        label = 'Postman',
        defaultDuty = true,
        offDutyPay = false,
        grades = {
            ['0'] = {
                name = 'Worker',
                payment = 50
            },
        },
    },


4. add ensure drc_postman into your server.cfg (make sure to start it after ox_lib and your target system!)

5. Enjoy your new postman job script from DRC SCRIPTS!
