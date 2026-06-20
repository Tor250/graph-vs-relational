// Q1: Поиск уникальных зданий и суммирование ресурсов для кинетического сплава

MATCH (target:Element {name: 'Кинетический сплав'})<-[:CRAFTS_INTO|PRODUCES*1..]-(build:Element {category: 'здание'})
WITH DISTINCT build
MATCH (res:Element)-[r:CRAFTS_INTO]->(build)
RETURN build.name AS `Найденное здание`, 
       res.name AS `Материал для стройки`, 
       r.quantity AS `Цена (шт)`
ORDER BY build.name, res.name;

MATCH (target:Element {name: 'Кинетический сплав'})<-[:CRAFTS_INTO|PRODUCES*1..]-(build:Element {category: 'здание'})
WITH DISTINCT build
MATCH (res:Element)-[r:CRAFTS_INTO]->(build)
RETURN res.name AS `Материал для стройки`, 
       sum(r.quantity) AS `Всего необходимо (шт)`
ORDER BY `Всего необходимо (шт)` DESC;


// Q2: Стоимость строительства здания "Тигель кинетического сплава"

MATCH (ingredient:Element)-[r:CRAFTS_INTO]->(target:Element {name: 'Тигель кинетического сплава'})
RETURN ingredient.name AS `Ингредиент`,
       r.quantity AS `Количество (шт)`
ORDER BY r.quantity DESC;


// Q3: Что сломается, если полностью исчезнет Торий

MATCH (thorium:Element {name: 'Торий'})-[:CRAFTS_INTO|PRODUCES*1..]->(affected:Element)
WITH DISTINCT affected
RETURN affected.name AS `Недоступный элемент`,
       affected.category AS `Категория`
ORDER BY affected.category, affected.name;


// Q4: Поиск базового сырья (предметы без ингредиентов)

MATCH (node:Element {category: 'предмет'})
WHERE NOT (:Element {category: 'предмет'})-[:CRAFTS_INTO]->(node)
OPTIONAL MATCH (node)-[r:CRAFTS_INTO]->(:Element)
RETURN node.name AS `Базовый ресурс`,
       count(r) AS `Используется в рецептах (раз)`
ORDER BY `Используется в рецептах (раз)` DESC, node.name;


// Q5: Подсчет мощности уникальных зданий в цепочке Фазовой ткани

MATCH (target:Element {name: 'Фазовая ткань'})<-[:CRAFTS_INTO|PRODUCES*1..]-(build:Element {category: 'здание'})
WHERE build.power_consumption > 0
WITH DISTINCT build
RETURN build.name AS `Здание цепочки`, 
       build.power_consumption AS `Мощность (Вт)`
ORDER BY build.power_consumption DESC, build.name;

MATCH (target:Element {name: 'Фазовая ткань'})<-[:CRAFTS_INTO|PRODUCES*1..]-(build:Element {category: 'здание'})
WHERE build.power_consumption > 0
WITH DISTINCT build
RETURN count(build) AS `Количество заводов цепочки`,
       sum(build.power_consumption) AS `Общая мощность цепочки (Вт)`;
