INSERT IGNORE INTO `account_roles` (`name`) VALUES
('novice'),
('experienced'),
('advanced'),
('manager'),
('owner');

INSERT IGNORE INTO `ox_groups` ( `name`, `label`, `colour`, `hasAccount`) VALUES
( 'vanilla', 'Vanilla Unicorn', NULL, 1 ),
( 'bahama', 'Bahama Mamas', NULL, 1 );

INSERT IGNORE INTO `ox_group_grades` (`group`, `grade`, `label`, `accountRole`) VALUES
('vanilla', 0, 'Recruit', NULL),
('vanilla', 1, 'Novice', 'novice'),
('vanilla', 2, 'Experienced', 'experienced'),
('vanilla', 3, 'Advanced', 'advanced'),
('vanilla', 4, 'Manager', 'manager'),
('vanilla', 5, 'Owner', 'owner'),

('bahama', 0, 'Recruit', NULL),
('bahama', 1, 'Novice', 'novice'),
('bahama', 2, 'Experienced', 'experienced'),
('bahama', 3, 'Advanced', 'advanced'),
('bahama', 4, 'Manager', 'manager'),
('bahama', 5, 'Owner', 'owner');