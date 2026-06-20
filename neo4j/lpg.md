# Labeled Property Graph (LPG) - Производственные цепочки Эрекира

Модель графа для предметной области "Крафт и производство в Mindustry". Узлы хранят характеристики элементов, а направленные рёбра отражают логику технологического процесса.

## Описание графа (Graphviz DOT)

```dot
digraph G {
    rankdir=LR;
    node [shape=box, style=rounded, fontname="Helvetica", fontsize=10];
    edge [fontname="Helvetica", fontsize=9];

    Building [label="Element (Здание)\n\n• element_id (int, unique)\n• название (varchar, unique)\n• категория = 'здание'\n• потребление_энергии (int)", fillcolor="lightgreen", style="filled,rounded"];
    
    Item [label="Element (Предмет)\n\n• element_id (int, unique)\n• название (varchar, unique)\n• категория = 'предмет'\n", fillcolor="lightyellow", style="filled,rounded"];

    Item -> Building [label="ингредиент_крафта\nколичество: decimal", color="blue", fontsize=9, dir=forward];
    Item -> Item [label="ингредиент_крафта\nколичество: decimal", color="blue", fontsize=9, dir=forward, constraint=false];
    
    Building -> Item [label="производит\nколичество: decimal", color="red", fontsize=9, dir=forward, labeldistance=2.5, labelangle=-45];
}
```

## Спецификация элементов графовой модели

### 1. Узлы (Nodes)
* **Метки (Labels)**: Все сущности имеют единую базовую метку `Element`. Логическое разделение на здания и предметы выполняется на уровне свойств.
* **Свойства (Properties)**:
  * `element_id` - уникальный целочисленный идентификатор элемента (аналог PRIMARY KEY).
  * `name` - уникальное русскоязычное название игрового объекта.
  * `category` - маркер типа элемента (принимает строго значения 'здание' или 'предмет').
  * `power_consumption` - пассивное потребление электрической мощности в ваттах (заполнено только для зданий; у предметов это свойство отсутствует).

### 2. Связи (Relationships)
* **`ингредиент_крафта`** - направленная связь от узла-ингредиента к узлу-результату (может связывать пары предмет→предмет или предмет→здание). Содержит числовое свойство `quantity`, указывающее необходимое количество ресурса для крафта или постройки.
* **`производит`** - направленная связь от узла-здания к узлу-предмету. Означает, что данный предмет технологически производится в указанном строении. Содержит свойство `quantity`, отражающее базовую производительность за один цикл.

## Ограничения целостности и индексы схемы

Для обеспечения эквивалентности реляционным ограничениям (PRIMARY KEY, UNIQUE, INDEX) в графовой СУБД развернуты следующие структуры:

```cypher
CREATE CONSTRAINT element_id IF NOT EXISTS FOR (e:Element) REQUIRE e.element_id IS UNIQUE;
CREATE CONSTRAINT element_name IF NOT EXISTS FOR (e:Element) REQUIRE e.name IS UNIQUE;
CREATE INDEX element_category IF NOT EXISTS FOR (e:Element) ON (e.category);
```
