# Код сгенерирован с помощью Qwen
import random
import time
import statistics
import psycopg2
from neo4j import GraphDatabase

PG_DSN = "host=localhost port=5432 dbname=mindustry user=mindustry password=mindustry"
NEO4J_URI = "bolt://localhost:7687"
NEO4J_AUTH = ("neo4j", "mindustry")

NUM_NODES = 50000
NUM_EDGES = 150000
WARMUP_RUNS = 3
BENCHMARK_RUNS = 7

def generate_fake_data():
    print(f"Генерация фейкового графа на {NUM_NODES} узлов и {NUM_EDGES} связей...")
    random.seed(42)
    
    nodes = []
    for i in range(1, NUM_NODES + 1):
        category = 'здание' if i % 4 == 0 else 'предмет'
        power = random.randint(10, 500) if category == 'здание' else 0
        nodes.append({
            'id': i,
            'name': f'Фейковый_Элемент_{i}',
            'category': category,
            'power': power
        })
        
    edges_registry = set()
    edges = []
    
    while len(edges) < NUM_EDGES:
        parent = random.randint(1, NUM_NODES - 1)
        child = random.randint(parent + 1, NUM_NODES)
        
        dep_type = 'производит' if parent % 4 == 0 and child % 4 != 0 else 'ингредиент_крафта'
        
        unique_key = (parent, child, dep_type)
        if unique_key not in edges_registry:
            edges_registry.add(unique_key)
            amount = round(random.uniform(1.0, 50.0), 2)
            edges.append((parent, child, dep_type, amount))
        
    return nodes, edges

def load_postgres(nodes, edges):
    print("Заливка данных в PostgreSQL...")
    conn = psycopg2.connect(PG_DSN)
    cur = conn.cursor()
    
    cur.execute("TRUNCATE связи_элементов, характеристики_зданий, игровые_элементы CASCADE;")
    
    pg_nodes = [(n['id'], n['name'], n['category']) for n in nodes]
    cur.executemany("INSERT INTO игровые_элементы (id_элемента, название, категория) VALUES (%s, %s, %s);", pg_nodes)
    
    pg_chars = [(n['id'], n['power']) for n in nodes if n['category'] == 'здание']
    cur.executemany("INSERT INTO характеристики_зданий (id_элемента, потребление_энергии) VALUES (%s, %s);", pg_chars)
    
    cur.executemany("INSERT INTO связи_элементов (id_родителя, id_потомка, тип_зависимости, количество) VALUES (%s, %s, %s, %s);", edges)
    conn.commit()
    cur.execute("ANALYZE;")
    cur.close()
    return conn

def load_neo4j(nodes, edges):
    print("Заливка данных в Neo4j...")
    driver = GraphDatabase.driver(NEO4J_URI, auth=NEO4J_AUTH)
    
    with driver.session() as session:
        session.run("MATCH (n) DETACH DELETE n;")
        
        session.run("CREATE CONSTRAINT element_id IF NOT EXISTS FOR (e:Element) REQUIRE e.element_id IS UNIQUE;")
        session.run("CREATE CONSTRAINT element_name IF NOT EXISTS FOR (e:Element) REQUIRE e.name IS UNIQUE;")
        session.run("CREATE INDEX element_category IF NOT EXISTS FOR (e:Element) ON (e.category);")
        session.run("CALL db.awaitIndexes();")
        
        session.run("""
            UNWIND $nodes AS row
            MERGE (e:Element {element_id: row.id})
            SET e.name = row.name, e.category = row.category, e.power_consumption = row.power
        """, nodes=nodes)
        
        neo_edges = [{'from_id': e[0], 'to_id': e[1], 'type': e[2], 'quantity': e[3]} for e in edges]
        
        session.run("""
            UNWIND $edges AS rel
            MATCH (from:Element {element_id: rel.from_id})
            MATCH (to:Element {element_id: rel.to_id})
            WITH from, to, rel WHERE rel.type = 'ингредиент_крафта'
            MERGE (from)-[r:CRAFTS_INTO]->(to)
            SET r.quantity = rel.quantity
        """, edges=neo_edges)
        
        session.run("""
            UNWIND $edges AS rel
            MATCH (from:Element {element_id: rel.from_id})
            MATCH (to:Element {element_id: rel.to_id})
            WITH from, to, rel WHERE rel.type = 'производит'
            MERGE (from)-[r:PRODUCES]->(to)
            SET r.quantity = rel.quantity
        """, edges=neo_edges)
        
    return driver

def run_test(test_name, pg_conn, neo_driver, pg_query, neo_query, target_name):
    pg_cur = pg_conn.cursor()
    pg_times = []
    pg_res = None
    
    for i in range(WARMUP_RUNS + BENCHMARK_RUNS):
        start = time.perf_counter()
        pg_cur.execute(pg_query, (target_name,))
        res = pg_cur.fetchone()
        end = time.perf_counter()
        if i >= WARMUP_RUNS:
            pg_times.append(end - start)
        if i == WARMUP_RUNS + BENCHMARK_RUNS - 1:
            pg_res = float(res[0]) if res and res[0] is not None else 0.0
    pg_cur.close()

    neo_times = []
    neo_res = None
    with neo_driver.session() as session:
        for i in range(WARMUP_RUNS + BENCHMARK_RUNS):
            start = time.perf_counter()
            result = session.run(neo_query, target_name=target_name)
            single_res = result.single()
            end = time.perf_counter()
            if i >= WARMUP_RUNS:
                neo_times.append(end - start)
            if i == WARMUP_RUNS + BENCHMARK_RUNS - 1:
                neo_res = float(single_res['total']) if single_res and single_res['total'] is not None else 0.0

    assert abs(pg_res - neo_res) < 1e-2, f"Ошибка в тесте '{test_name}': PG={pg_res}, Neo4j={neo_res}"
    
    pg_med = statistics.median(pg_times)
    neo_med = statistics.median(neo_times)
    
    print(f"\n--- {test_name} (target: {target_name}) ---")
    print(f"Результат: {pg_res}")
    print(f"PostgreSQL: медиана {pg_med:.6f} сек")
    print(f"Neo4j:      медиана {neo_med:.6f} сек")
    if pg_med < neo_med:
        print(f"-> PostgreSQL быстрее в {neo_med/pg_med:.1f} раз")
    else:
        print(f"-> Neo4j быстрее в {pg_med/neo_med:.1f} раз")
        
    return pg_med, neo_med

if __name__ == "__main__":
    nodes, edges = generate_fake_data()
    
    pg_conn = load_postgres(nodes, edges)
    neo_driver = load_neo4j(nodes, edges)
    
    late_items = [n['name'] for n in nodes if n['category'] == 'предмет' and n['id'] > NUM_NODES * 0.8]
    early_items = [n['name'] for n in nodes if n['category'] == 'предмет' and n['id'] < NUM_NODES * 0.2]
    late_buildings = [n['name'] for n in nodes if n['category'] == 'здание' and n['id'] > NUM_NODES * 0.8]
    
    tests = [
        {
            "name": "Test 1: Ресурсы для зданий в цепочке (аналог Q1)",
            "target": random.choice(late_items),
            "pg": """
                WITH RECURSIVE chain AS (
                    SELECT id_элемента AS id FROM игровые_элементы WHERE название = %s
                    UNION
                    SELECT se.id_родителя FROM связи_элементов se JOIN chain c ON se.id_потомка = c.id
                )
                SELECT COALESCE(SUM(se_build.количество), 0)
                FROM связи_элементов se_build
                WHERE se_build.id_потомка IN (SELECT id FROM chain WHERE id IN (SELECT id_элемента FROM игровые_элементы WHERE категория = 'здание'))
                AND se_build.тип_зависимости = 'ингредиент_крафта';
            """,
            "neo": """
                MATCH (target:Element {name: $target_name})<-[:CRAFTS_INTO|PRODUCES*1..]-(build:Element {category: 'здание'})
                WITH DISTINCT build
                MATCH (res:Element)-[r:CRAFTS_INTO]->(build)
                RETURN sum(r.quantity) AS total
            """
        },
        {
            "name": "Test 2: Прямые ингредиенты для здания (аналог Q2)",
            "target": random.choice(late_buildings),
            "pg": """
                SELECT COALESCE(SUM(количество), 0)
                FROM связи_элементов
                WHERE id_потомка = (SELECT id_элемента FROM игровые_элементы WHERE название = %s)
                AND тип_зависимости = 'ингредиент_крафта';
            """,
            "neo": """
                MATCH (res:Element)-[r:CRAFTS_INTO]->(target:Element {name: $target_name})
                RETURN sum(r.quantity) AS total
            """
        },
        {
            "name": "Test 3: Затронутые элементы при исчезновении (аналог Q3)",
            "target": random.choice(early_items),
            "pg": """
                WITH RECURSIVE downstream AS (
                    SELECT id_элемента AS id FROM игровые_элементы WHERE название = %s
                    UNION
                    SELECT se.id_потомка FROM связи_элементов se JOIN downstream d ON se.id_родителя = d.id
                )
                SELECT COUNT(*) - 1 FROM downstream;
            """,
            "neo": """
                MATCH (target:Element {name: $target_name})-[:CRAFTS_INTO|PRODUCES*1..]->(affected:Element)
                RETURN count(DISTINCT affected) AS total
            """
        },
        {
            "name": "Test 4: Мощность зданий, производящих предмет (аналог Q4)",
            "target": random.choice(late_items),
            "pg": """
                SELECT COALESCE(SUM(хз.потребление_энергии), 0)
                FROM связи_элементов se
                JOIN характеристики_зданий хз ON se.id_родителя = хз.id_элемента
                WHERE se.id_потомка = (SELECT id_элемента FROM игровые_элементы WHERE название = %s)
                AND se.тип_зависимости = 'производит';
            """,
            "neo": """
                MATCH (target:Element {name: $target_name})<-[:PRODUCES]-(build:Element {category: 'здание'})
                RETURN sum(build.power_consumption) AS total
            """
        },
        {
            "name": "Test 5: Суммарная мощность зданий в цепочке (аналог Q5)",
            "target": random.choice(late_items),
            "pg": """
                WITH RECURSIVE chain AS (
                    SELECT id_элемента AS id FROM игровые_элементы WHERE название = %s
                    UNION
                    SELECT se.id_родителя FROM связи_элементов se JOIN chain c ON se.id_потомка = c.id
                )
                SELECT COALESCE(SUM(хз.потребление_энергии), 0)
                FROM chain
                JOIN характеристики_зданий хз ON chain.id = хз.id_элемента;
            """,
            "neo": """
                MATCH (target:Element {name: $target_name})<-[:CRAFTS_INTO|PRODUCES*1..]-(build:Element {category: 'здание'})
                WITH DISTINCT build
                RETURN sum(build.power_consumption) AS total
            """
        }
    ]
    
    print("\n=== ЗАПУСК СРАВНИТЕЛЬНОГО ТЕСТИРОВАНИЯ 5 ТИПОВ ЗАПРОСОВ ===")
    
    total_pg_time = 0
    total_neo_time = 0
    
    for t in tests:
        pg_med, neo_med = run_test(t["name"], pg_conn, neo_driver, t["pg"], t["neo"], t["target"])
        total_pg_time += pg_med
        total_neo_time += neo_med
        
    print("\n=== ИТОГОВАЯ СТАТИСТИКА ===")
    print(f"Суммарное медианное время PostgreSQL: {total_pg_time:.6f} сек")
    print(f"Суммарное медианное время Neo4j:      {total_neo_time:.6f} сек")
    
    if total_pg_time < total_neo_time:
        print(f"В среднем PostgreSQL быстрее в {total_neo_time/total_pg_time:.1f} раз.")
    else:
        print(f"В среднем Neo4j быстрее в {total_pg_time/total_neo_time:.1f} раз.")
        
    pg_conn.close()
    neo_driver.close()