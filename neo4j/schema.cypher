CREATE CONSTRAINT element_id IF NOT EXISTS
FOR (e:Element) REQUIRE e.element_id IS UNIQUE;

CREATE CONSTRAINT element_name IF NOT EXISTS
FOR (e:Element) REQUIRE e.name IS UNIQUE;

CREATE INDEX element_category IF NOT EXISTS
FOR (e:Element) ON (e.category);

UNWIND [
  {element_id: 1,  name: 'Плазменный бур',              category: 'здание',  power_consumption: 9},
  {element_id: 2,  name: 'Ударная дрель',               category: 'здание',  power_consumption: 160},
  {element_id: 3,  name: 'Большой плазменный бур',      category: 'здание',  power_consumption: 48},
  {element_id: 4,  name: 'Дробитель скал',              category: 'здание',  power_consumption: 11},
  {element_id: 5,  name: 'Усиленный насос',             category: 'здание',  power_consumption: 0},
  {element_id: 6,  name: 'Жерловой конденсатор',        category: 'здание',  power_consumption: 30},
  {element_id: 7,  name: 'Кремниевая дуговая печь',     category: 'здание',  power_consumption: 300},
  {element_id: 8,  name: 'Электролизер',                category: 'здание',  power_consumption: 60},
  {element_id: 9,  name: 'Окислительная камера',        category: 'здание',  power_consumption: 30},
  {element_id: 10, name: 'Тигель кинетического сплава', category: 'здание',  power_consumption: 90},
  {element_id: 11, name: 'Атмосферный концентратор',    category: 'здание',  power_consumption: 120},
  {element_id: 12, name: 'Синтезатор циана',            category: 'здание',  power_consumption: 120},
  {element_id: 13, name: 'Карбидовый тигель',           category: 'здание',  power_consumption: 120},
  {element_id: 14, name: 'Фазовый синтезатор',          category: 'здание',  power_consumption: 480}
] AS row
MERGE (e:Element {element_id: row.element_id})
SET e.name = row.name,
    e.category = row.category,
    e.power_consumption = row.power_consumption;

UNWIND [
  {element_id: 15, name: 'Бериллий',    category: 'предмет'},
  {element_id: 16, name: 'Графит',      category: 'предмет'},
  {element_id: 17, name: 'Песок',       category: 'предмет'},
  {element_id: 18, name: 'Вода',        category: 'предмет'},
  {element_id: 19, name: 'Шлак',        category: 'предмет'},
  {element_id: 20, name: 'Аркицит',     category: 'предмет'},
  {element_id: 21, name: 'Вольфрам',    category: 'предмет'},
  {element_id: 22, name: 'Торий',       category: 'предмет'},
  {element_id: 23, name: 'Кремний',     category: 'предмет'},
  {element_id: 24, name: 'Кинетический сплав', category: 'предмет'},
  {element_id: 25, name: 'Фазовая ткань',      category: 'предмет'},
  {element_id: 26, name: 'Озон',        category: 'предмет'},
  {element_id: 27, name: 'Водород',     category: 'предмет'},
  {element_id: 28, name: 'Азот',        category: 'предмет'},
  {element_id: 29, name: 'Оксид',       category: 'предмет'},
  {element_id: 30, name: 'Циан',        category: 'предмет'},
  {element_id: 31, name: 'Карбид',      category: 'предмет'}
] AS row
MERGE (e:Element {element_id: row.element_id})
SET e.name = row.name,
    e.category = row.category;



UNWIND [

  {ingredient: 'Бериллий',      product: 'Большой плазменный бур', quantity: 100},
  {ingredient: 'Кремний',        product: 'Большой плазменный бур', quantity: 100},
  {ingredient: 'Вольфрам',       product: 'Большой плазменный бур', quantity: 70},
  {ingredient: 'Оксид',          product: 'Большой плазменный бур', quantity: 2},


  {ingredient: 'Графит',         product: 'Ударная дрель', quantity: 60},
  {ingredient: 'Кремний',        product: 'Ударная дрель', quantity: 70},
  {ingredient: 'Бериллий',       product: 'Ударная дрель', quantity: 90},
  
  {ingredient: 'Бериллий',       product: 'Дробитель скал', quantity: 20},
  {ingredient: 'Графит',         product: 'Дробитель скал', quantity: 25},
  
  {ingredient: 'Бериллий',       product: 'Кремниевая дуговая печь', quantity: 70},
  {ingredient: 'Графит',         product: 'Кремниевая дуговая печь', quantity: 80},
  
  {ingredient: 'Графит',         product: 'Кремний', quantity: 1.2},
  {ingredient: 'Песок',          product: 'Кремний', quantity: 4.8},
  
  {ingredient: 'Графит',         product: 'Электролизер', quantity: 40},
  {ingredient: 'Кремний',        product: 'Электролизер', quantity: 50},
  {ingredient: 'Бериллий',       product: 'Электролизер', quantity: 130},
  {ingredient: 'Вольфрам',       product: 'Электролизер', quantity: 80},
  
  {ingredient: 'Вода',           product: 'Озон', quantity: 10},
  {ingredient: 'Вода',           product: 'Водород', quantity: 10},
  
  {ingredient: 'Графит',         product: 'Окислительная камера', quantity: 80},
  {ingredient: 'Кремний',        product: 'Окислительная камера', quantity: 100},
  {ingredient: 'Бериллий',       product: 'Окислительная камера', quantity: 120},
  {ingredient: 'Вольфрам',       product: 'Окислительная камера', quantity: 120},
  
  {ingredient: 'Озон',           product: 'Оксид', quantity: 2},
  {ingredient: 'Бериллий',       product: 'Оксид', quantity: 0.5},
  
  {ingredient: 'Графит',         product: 'Тигель кинетического сплава', quantity: 80},
  {ingredient: 'Кремний',        product: 'Тигель кинетического сплава', quantity: 100},
  {ingredient: 'Вольфрам',       product: 'Тигель кинетического сплава', quantity: 80},
  {ingredient: 'Оксид',          product: 'Тигель кинетического сплава', quantity: 80},
  
  {ingredient: 'Кремний',        product: 'Кинетический сплав', quantity: 4},
  {ingredient: 'Шлак',           product: 'Кинетический сплав', quantity: 160},
  
  {ingredient: 'Кремний',        product: 'Атмосферный концентратор', quantity: 150},
  {ingredient: 'Бериллий',       product: 'Атмосферный концентратор', quantity: 180},
  {ingredient: 'Оксид',          product: 'Атмосферный концентратор', quantity: 60},
  
  {ingredient: 'Кремний',        product: 'Синтезатор циана', quantity: 120},
  {ingredient: 'Бериллий',       product: 'Синтезатор циана', quantity: 140},
  {ingredient: 'Оксид',          product: 'Синтезатор циана', quantity: 40},
  {ingredient: 'Карбид',         product: 'Синтезатор циана', quantity: 80},
  
  {ingredient: 'Аркицит',        product: 'Циан', quantity: 160},
  {ingredient: 'Графит',         product: 'Циан', quantity: 3},
  
  {ingredient: 'Торий',          product: 'Карбидовый тигель', quantity: 150},
  {ingredient: 'Вольфрам',       product: 'Карбидовый тигель', quantity: 110},
  {ingredient: 'Оксид',          product: 'Карбидовый тигель', quantity: 60},
  
  {ingredient: 'Вольфрам',       product: 'Карбид', quantity: 3.555},
  {ingredient: 'Графит',         product: 'Карбид', quantity: 5.333},
  
  {ingredient: 'Торий',          product: 'Фазовый синтезатор', quantity: 100},
  {ingredient: 'Кремний',        product: 'Фазовый синтезатор', quantity: 100},
  {ingredient: 'Вольфрам',       product: 'Фазовый синтезатор', quantity: 200},
  {ingredient: 'Карбид',         product: 'Фазовый синтезатор', quantity: 90},
  
  {ingredient: 'Торий',          product: 'Фазовая ткань', quantity: 4},
  {ingredient: 'Песок',          product: 'Фазовая ткань', quantity: 12},
  {ingredient: 'Озон',           product: 'Фазовая ткань', quantity: 8},
  
  {ingredient: 'Графит',         product: 'Жерловой конденсатор', quantity: 20},
  {ingredient: 'Бериллий',       product: 'Жерловой конденсатор', quantity: 60},
  
  {ingredient: 'Кремний',        product: 'Усиленный насос', quantity: 20},
  {ingredient: 'Бериллий',       product: 'Усиленный насос', quantity: 40},
  {ingredient: 'Вольфрам',         product: 'Усиленный насос', quantity: 30},
  
  {ingredient: 'Водород',        product: 'Аркицит', quantity: 1.5},
  {ingredient: 'Водород',        product: 'Шлак', quantity: 1.5}
] AS row
MATCH (ingredient:Element {name: row.ingredient})
MATCH (product:Element {name: row.product})
MERGE (ingredient)-[r:CRAFTS_INTO]->(product)
SET r.quantity = row.quantity;


UNWIND [
  {factory: 'Большой плазменный бур',  output: 'Торий',         quantity: 1.8},
  
  {factory: 'Плазменный бур',          output: 'Бериллий',      quantity: 0.75},
  {factory: 'Плазменный бур',          output: 'Графит',        quantity: 0.75},
  
  {factory: 'Ударная дрель',           output: 'Вольфрам',      quantity: 1.33},
  
  {factory: 'Дробитель скал',          output: 'Песок',         quantity: 1.09},
  
  {factory: 'Кремниевая дуговая печь', output: 'Кремний',       quantity: 4.8},
  
  {factory: 'Электролизер',            output: 'Озон',          quantity: 4},
  {factory: 'Электролизер',            output: 'Водород',       quantity: 6},
  
  {factory: 'Окислительная камера',    output: 'Оксид',         quantity: 0.5},
  
  {factory: 'Тигель кинетического сплава', output: 'Кинетический сплав', quantity: 1.333},
  
  {factory: 'Атмосферный концентратор', output: 'Азот',         quantity: 16},
  
  {factory: 'Синтезатор циана',        output: 'Циан',          quantity: 12},
  
  {factory: 'Карбидовый тигель',       output: 'Карбид',        quantity: 1.777},
  
  {factory: 'Фазовый синтезатор',      output: 'Фазовая ткань', quantity: 2},
  
  {factory: 'Жерловой конденсатор',    output: 'Вода',          quantity: 30},
  
  {factory: 'Усиленный насос',         output: 'Шлак',          quantity: 80},
  {factory: 'Усиленный насос',         output: 'Аркицит',       quantity: 80}
] AS row
MATCH (factory:Element {name: row.factory})
MATCH (output:Element {name: row.output})
MERGE (factory)-[r:PRODUCES]->(output)
SET r.quantity = row.quantity;