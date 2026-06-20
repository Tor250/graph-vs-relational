-- Q1: Поиск уникальных зданий и суммирование ресурсов для кинетического сплава
WITH RECURSIVE цепочка_элементов AS (
    SELECT id_элемента AS id
    FROM игровые_элементы 
    WHERE название = 'Кинетический сплав'
    
    UNION

    SELECT se.id_родителя
    FROM связи_элементов se
    JOIN цепочка_элементов цэ ON se.id_потомка = цэ.id
)
SELECT 
    ie_build.название AS "Найденное здание",
    ie_res.название AS "Материал для стройки",
    se_build.количество AS "Цена (шт)"
FROM связи_элементов se_build
JOIN игровые_элементы ie_build ON se_build.id_потомка = ie_build.id_элемента
JOIN игровые_элементы ie_res ON se_build.id_родителя = ie_res.id_элемента
WHERE ie_build.id_элемента IN (
    SELECT id FROM цепочка_элементов 
    WHERE id IN (SELECT id_элемента FROM игровые_элементы WHERE категория = 'здание')
)
AND se_build.тип_зависимости = 'ингредиент_крафта'
ORDER BY ie_build.название, ie_res.название;


WITH RECURSIVE цепочка_элементов AS (
    SELECT id_элемента AS id
    FROM игровые_элементы 
    WHERE название = 'Кинетический сплав'
    
    UNION


    SELECT se.id_родителя
    FROM связи_элементов se
    JOIN цепочка_элементов цэ ON se.id_потомка = цэ.id
)
SELECT 
    ie_res.название AS "Материал для стройки",
    ROUND(SUM(se_build.количество), 2) AS "Всего необходимо (шт)"
FROM связи_элементов se_build
JOIN игровые_элементы ie_res ON se_build.id_родителя = ie_res.id_элемента
WHERE se_build.id_потомка IN (
    SELECT id FROM цепочка_элементов 
    WHERE id IN (SELECT id_элемента FROM игровые_элементы WHERE категория = 'здание')
)
AND se_build.тип_зависимости = 'ингредиент_крафта'
GROUP BY ie_res.название
ORDER BY "Всего необходимо (шт)" DESC;



-- Q2: Стоимость строительства здания "Тигель кинетического сплава"
SELECT 
    ie_res.название AS "Ингредиент",
    se.количество AS "Количество (шт)"
FROM связи_элементов se
JOIN игровые_элементы ie_res ON se.id_родителя = ie_res.id_элемента
WHERE se.id_потомка = (SELECT id_элемента FROM игровые_элементы WHERE название = 'Тигель кинетического сплава')
  AND se.тип_зависимости = 'ингредиент_крафта'
ORDER BY se.количество DESC;





-- Q3: Что сломается, если полностью исчезнет Торий
WITH RECURSIVE каскадный_сбой AS (
    SELECT id_потомка AS id
    FROM связи_элементов
    WHERE id_родителя = (SELECT id_элемента FROM игровые_элементы WHERE название = 'Торий')
    UNION
    SELECT se.id_потомка
    FROM связи_элементов se
    JOIN каскадный_сбой кс ON se.id_родителя = кс.id
)
SELECT DISTINCT ie.название AS "Недоступный элемент", ie.категория AS "Категория"
FROM каскадный_сбой кс
JOIN игровые_элементы ie ON ie.id_элемента = кс.id
ORDER BY "Категория" DESC, "Недоступный элемент";



-- Q4: Поиск базового сырья (предметы без ингредиентов)
SELECT
    ie.название AS "Базовый ресурс",
    (
        SELECT COUNT(DISTINCT se_usage.id_потомка) 
        FROM связи_элементов se_usage 
        WHERE se_usage.id_родителя = ie.id_элемента 
          AND se_usage.тип_зависимости = 'ингредиент_крафта'
    ) AS "Используется в рецептах (раз)"
FROM игровые_элементы ie
WHERE ie.категория = 'предмет'
  AND ie.id_элемента NOT IN (
      SELECT DISTINCT id_потомка 
      FROM связи_элементов 
      WHERE тип_зависимости = 'ингредиент_крафта'
  )
ORDER BY "Используется в рецептах (раз)" DESC, ie.название;




-- Q5: Подсчет мощности уникальных зданий в цепочке Фазовой ткани
WITH RECURSIVE цепочка_элементов AS (
    SELECT id_элемента AS id
    FROM игровые_элементы 
    WHERE название = 'Фазовая ткань'
    
    UNION
    
    SELECT se.id_родителя
    FROM связи_элементов se
    JOIN цепочка_элементов цэ ON se.id_потомка = цэ.id
)
SELECT 
    ie.название AS "Здание цепочки",
    hz.потребление_энергии AS "Мощность (Вт)"
FROM характеристики_зданий hz
JOIN игровые_элементы ie ON hz.id_элемента = ie.id_элемента
WHERE hz.id_элемента IN (
    SELECT id FROM цепочка_элементов
)
AND hz.потребление_энергии > 0
ORDER BY hz.потребление_энергии DESC, ie.название;


WITH RECURSIVE цепочка_элементов AS (
    SELECT id_элемента AS id
    FROM игровые_элементы 
    WHERE название = 'Фазовая ткань'
    
    UNION
    
    SELECT se.id_родителя
    FROM связи_элементов se
    JOIN цепочка_элементов цэ ON se.id_потомка = цэ.id
)
SELECT 
    COUNT(DISTINCT hz.id_элемента) AS "Количество заводов цепочки",
    SUM(hz.потребление_энергии) AS "Общая мощность цепочки (Вт)"
FROM характеристики_зданий hz
WHERE hz.id_элемента IN (
    SELECT id FROM цепочка_элементов
) 
AND hz.потребление_энергии > 0;
