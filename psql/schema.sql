DROP TABLE IF EXISTS связи_элементов CASCADE;
DROP TABLE IF EXISTS характеристики_зданий CASCADE;
DROP TABLE IF EXISTS игровые_элементы CASCADE;

CREATE TABLE игровые_элементы (
    id_элемента SERIAL PRIMARY KEY,
    название VARCHAR(128) NOT NULL UNIQUE,
    категория VARCHAR(32) NOT NULL,
    CONSTRAINT chk_категория_элемента CHECK (категория IN ('здание', 'предмет'))
);

CREATE INDEX ix_игровые_элементы_категория ON игровые_элементы(категория);


CREATE TABLE характеристики_зданий (
    id_элемента INTEGER PRIMARY KEY REFERENCES игровые_элементы(id_элемента) ON DELETE CASCADE,
    потребление_энергии INTEGER NOT NULL DEFAULT 0,

    CONSTRAINT chk_положительная_энергия CHECK (потребление_энергии >= 0)
);

CREATE TABLE связи_элементов (
    id_родителя INTEGER NOT NULL REFERENCES игровые_элементы(id_элемента) ON DELETE CASCADE,
    id_потомка INTEGER NOT NULL REFERENCES игровые_элементы(id_элемента) ON DELETE CASCADE,
    тип_зависимости VARCHAR(32) NOT NULL,
    количество DECIMAL(8, 2) NOT NULL DEFAULT 0,
    
    PRIMARY KEY (id_родителя, id_потомка, тип_зависимости),
    CONSTRAINT chk_исключение_петель CHECK (id_родителя <> id_потомка),
    CONSTRAINT chk_валидность_типа CHECK (тип_зависимости IN ('ингредиент_крафта', 'производит')),
    CONSTRAINT chk_кол_во CHECK (количество > 0)

);

CREATE INDEX ix_зависимости_родитель ON связи_элементов(id_родителя);
CREATE INDEX ix_зависимости_потомок ON связи_элементов(id_потомка);
CREATE INDEX ix_зависимости_тип ON связи_элементов(тип_зависимости);