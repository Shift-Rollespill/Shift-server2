ESX INSTALL QUIDE

If u use ox_inventory please open install_OX.md and close this file!
1. Download all dependencies!
    Dependencies:
    ox_lib | https://github.com/overextended/ox_lib
    es_extended / qb-core / qbox
    qtarget / qb-target / ox_target
    lockpick | https://github.com/baguscodestudio/lockpick

ITEMS 

2. Add Item to your server
    Use this insert in your database or use esx_items.sql!

INSERT INTO `items` (`name`, `label`, `weight`, `rare`, `can_remove`) VALUES
('apple_juice', 'Apple Juice', 1, 0, 1),
('beer_box', 'Beer Box', 1, 0, 1),
('cig_pack', 'Cigarette Pack', 1, 0, 1),
('coke', 'Coke', 1, 0, 1),
('diamond', 'Diamond', 1, 0, 1),
('drill', 'Drill', 1, 0, 1),
('ecola_big', 'E-Cola Bottle', 1, 0, 1),
('ecola_small', 'E-Cola Can', 1, 0, 1),
('fishsticks', 'Fish Sticks', 1, 0, 1),
('flour', 'Flour Bag', 1, 0, 1),
('gold', 'Gold Bar', 1, 0, 1),
('champ', 'Champagne', 1, 0, 1),
('chips', 'Potato Chips', 1, 0, 1),
('jewels', 'Jewels', 1, 0, 1),
('mayo', 'Mayonnaise Jar', 1, 0, 1),
('milk', 'Milk Bottle', 1, 0, 1),
('mustard', 'Mustard', 1, 0, 1),
('orange_big', 'Large Orange', 1, 0, 1),
('seafood', 'Seafood Package', 1, 0, 1),
('sprunk_big', 'Sprunk Bottle', 1, 0, 1),
('sweetcorn', 'Sweet Corn', 1, 0, 1),
('tablet', 'Tablet', 1, 0, 1),
('weld_set', 'Welding Set', 1, 0, 1),
('hack_set', 'Hacking Set', 1, 0, 1),
('fingerprint_tape', 'Fingerprint Tape', 1, 0, 1),
('crowbar', 'Crowbar', 1, 0, 1),
('plan', 'Plan', 1, 0, 1);



3. Add Images to your inventory
    if your are using esx_inventory then 
    esx_inventoryhud > html > images
    Paste images from folder images to esx_inventoryhud > html > images

4. add ensure drc_houserobbery into your server.cfg (make sure to start it after ox_lib and your target system!)

5. Enjoy your new houserobbery script from DRC SCRIPTS!
