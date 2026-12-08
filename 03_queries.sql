-- ============================================================
-- Case 16. Pharmacy Management System
-- Файл: 03_queries.sql  (PostgreSQL)
-- Құрылым: 1 сүзу | 2 агрегаттау | 3 GROUP BY / HAVING | 4 JOIN | 5 CASE | 6 деректерді басқару
-- Ескерту: CURRENT_DATE функциясы сұраныс орындалған күнді қайтарады.
-- ============================================================

-- ############ 1. СҮЗУ ЖӘНЕ ШЫҒАРУ (SELECT, DISTINCT, WHERE, AND/OR/NOT, BETWEEN, IN, LIKE, ORDER BY, LIMIT) ############

-- [Q01] Рецептсіз берілетін, бағасы 1000–3000 теңге аралығындағы препараттар (көп шартты сүзу)
SELECT trade_name, dosage_form, strength, pack_size, retail_price
FROM medicines
WHERE requires_prescription = FALSE
  AND retail_price BETWEEN 1000 AND 3000
ORDER BY retail_price DESC, trade_name
LIMIT 15;

-- [Q02] Каталогтағы өндіруші елдердің бірегей тізімі (DISTINCT)
SELECT DISTINCT country
FROM manufacturers
WHERE gmp_certified = TRUE
ORDER BY country;

-- [Q03] Атауы «А» әрпінен басталатын немесе құрамында «форте» бар препараттар (LIKE + OR)
SELECT medicine_id, trade_name, strength, retail_price
FROM medicines
WHERE trade_name LIKE 'А%' OR trade_name LIKE '%форте%'
ORDER BY trade_name, strength;

-- [Q04] 2026 жылдың 1-жартыжылдығында 1, 4, 7-филиалдардағы ең ірі аяқталған чектер (көп шартты: IN + BETWEEN-аралығы + AND)
SELECT sale_id, branch_id, sale_date, discount_pct, total_amount
FROM sales
WHERE branch_id IN (1, 4, 7)
  AND status = 'completed'
  AND sale_date >= '2026-01-01' AND sale_date < '2026-07-01'
ORDER BY total_amount DESC
LIMIT 10;

-- [Q05] Астана мен Алматыда тұрмайтын, лояльдік картасы жоқ клиенттер (NOT, NOT IN)
SELECT customer_id, full_name, city, registered_at
FROM customers
WHERE NOT has_loyalty_card
  AND city NOT IN ('Астана', 'Алматы')
ORDER BY registered_at
LIMIT 12;

-- [Q06] Жарамдылық мерзімі келесі 90 күнде бітетін партиялар (мерзімді бақылау)
SELECT batch_id, medicine_id, batch_number, expiry_date
FROM medicine_batches
WHERE expiry_date BETWEEN CURRENT_DATE AND CURRENT_DATE + 90
ORDER BY expiry_date;

-- [Q07] Рецептпен жасалған және жеңілдігі бар сатылымдар
SELECT sale_id, prescription_id, discount_pct, total_amount
FROM sales
WHERE prescription_id IS NOT NULL AND discount_pct > 0
ORDER BY total_amount DESC
LIMIT 10;

-- [Q08] Жалақысы 300 мың теңгеден жоғары, 2023 жылға дейін қабылданған фармацевтер (көп шартты)
SELECT employee_id, full_name, role, hire_date, salary
FROM employees
WHERE role IN ('pharmacist', 'senior_pharmacist')
  AND salary >= 300000
  AND hire_date < '2023-01-01'
ORDER BY salary DESC;

-- [Q09] Антибактериалдық (ATC J01) әсер етуші заттар тізімі
SELECT inn_name, atc_code
FROM active_substances
WHERE atc_code LIKE 'J01%'
ORDER BY atc_code;

-- ############ 2. АГРЕГАТТАУ (COUNT, SUM, AVG, MIN, MAX) ############

-- [Q10] Каталог көлемі: препарат, өндіруші, партия саны
SELECT COUNT(*) AS medicine_count,
       COUNT(DISTINCT manufacturer_id) AS manufacturers_in_use,
       SUM(CASE WHEN requires_prescription THEN 1 ELSE 0 END) AS rx_count
FROM medicines;

-- [Q11] 2025–2026 жылдардағы аяқталған сатылымдардың жалпы түсімі
SELECT SUM(total_amount) AS total_revenue, COUNT(*) AS receipts
FROM sales
WHERE status = 'completed';

-- [Q12] Орташа, ең кіші және ең үлкен чек
SELECT ROUND(AVG(total_amount), 2) AS avg_check,
       MIN(total_amount) AS min_check,
       MAX(total_amount) AS max_check
FROM sales
WHERE status = 'completed';

-- [Q13] Қоймадағы қалдықтың сатып алу бағасымен жалпы құны (капиталдану)
SELECT SUM(i.quantity * b.purchase_price) AS stock_value, SUM(i.quantity) AS units
FROM inventory i
JOIN medicine_batches b ON b.batch_id = i.batch_id;

-- [Q14] Қалдығы бар партиялардың ең ерте және ең кеш жарамдылық мерзімі
SELECT MIN(b.expiry_date) AS earliest_expiry, MAX(b.expiry_date) AS latest_expiry
FROM medicine_batches b
JOIN inventory i ON i.batch_id = b.batch_id
WHERE i.quantity > 0;

-- [Q15] Қайтарулар: саны және қайтарылған сома
SELECT COUNT(*) AS return_count, SUM(refund_amount) AS total_refund, ROUND(AVG(refund_amount), 2) AS avg_refund
FROM returns;

-- ############ 3. GROUP BY ЖӘНЕ HAVING ############

-- [Q16] GROUP BY: филиалдар бойынша чек саны және түсім
SELECT branch_id, COUNT(*) AS receipts, SUM(total_amount) AS revenue
FROM sales
WHERE status = 'completed'
GROUP BY branch_id
ORDER BY revenue DESC;

-- [Q17] GROUP BY: айлық сатылым динамикасы
SELECT TO_CHAR(sale_date, 'YYYY-MM') AS month, COUNT(*) AS receipts, SUM(total_amount) AS revenue
FROM sales
WHERE status = 'completed'
GROUP BY TO_CHAR(sale_date, 'YYYY-MM')
ORDER BY month;

-- [Q18] GROUP BY: төлем тәсілдері бойынша түсім
SELECT payment_method, COUNT(*) AS payments, SUM(amount) AS total_amount
FROM payments
WHERE status = 'paid'
GROUP BY payment_method
ORDER BY total_amount DESC;

-- [Q19] GROUP BY: санаттар бойынша препарат саны мен орташа баға
SELECT category_id, COUNT(*) AS medicines, ROUND(AVG(retail_price), 2) AS avg_price
FROM medicines
GROUP BY category_id
ORDER BY medicines DESC;

-- [Q20] GROUP BY: рөлдер бойынша қызметкер саны және орташа жалақы
SELECT role, COUNT(*) AS staff, ROUND(AVG(salary), 0) AS avg_salary
FROM employees
GROUP BY role
ORDER BY avg_salary DESC;

-- [Q21] GROUP BY: қайтару себептері бойынша
SELECT reason, COUNT(*) AS returns, SUM(refund_amount) AS refunded
FROM returns
GROUP BY reason
ORDER BY returns DESC;

-- [Q22] HAVING (WHERE + HAVING): 2026 жылы түсімі 150 000 теңгеден асатын филиалдар
SELECT branch_id, COUNT(*) AS receipts, SUM(total_amount) AS revenue
FROM sales
WHERE status = 'completed' AND sale_date >= '2026-01-01'
GROUP BY branch_id
HAVING SUM(total_amount) > 150000
ORDER BY revenue DESC;

-- [Q23] HAVING: 5 және одан көп аяқталған сатып алу жасаған клиенттер (белсенді клиенттер)
SELECT customer_id, COUNT(*) AS purchases, SUM(total_amount) AS spent
FROM sales
WHERE status = 'completed' AND customer_id IS NOT NULL
GROUP BY customer_id
HAVING COUNT(*) >= 5
ORDER BY spent DESC;

-- [Q24] HAVING: 15 данадан көп сатылған партиялар (бір партия бойынша, WHERE: аяқталған чектер)
SELECT si.batch_id, SUM(si.quantity) AS units_sold
FROM sale_items si
JOIN sales s ON s.sale_id = si.sale_id
WHERE s.status = 'completed'
GROUP BY si.batch_id
HAVING SUM(si.quantity) > 15
ORDER BY units_sold DESC;

-- [Q25] HAVING: орташа бағасы 4000 теңгеден жоғары санаттар (рецептурлық препараттар бойынша)
SELECT category_id, COUNT(*) AS medicines, ROUND(AVG(retail_price), 2) AS avg_price
FROM medicines
WHERE requires_prescription = TRUE
GROUP BY category_id
HAVING AVG(retail_price) > 4000
ORDER BY avg_price DESC;

-- [Q26] HAVING: жеткізілген жалпы сомасы 1 млн теңгеден асатын жеткізушілер (қабылданған құжаттар)
SELECT supplier_id, COUNT(*) AS invoices, SUM(total_amount) AS purchased
FROM purchases
WHERE status = 'received'
GROUP BY supplier_id
HAVING SUM(total_amount) > 1000000
ORDER BY purchased DESC;

-- [Q27] WHERE және HAVING айырмасы: WHERE жолдарды топтауға дейін, HAVING топтан кейін сүзеді
-- а) тек WHERE: Алматыдағы әрбір чек жеке жол ретінде таңдалады
SELECT COUNT(*) AS almaty_receipts
FROM sales
WHERE branch_id IN (4, 5, 6) AND total_amount > 5000;

-- [Q28] ... ә) HAVING: тек топтың жиынтық мәніне сүзу қолданылады (бір чекке емес, филиалға): 30 және одан көп ірі чегі бар филиалдар
SELECT branch_id, COUNT(*) AS receipts_over_5000
FROM sales
WHERE total_amount > 5000
GROUP BY branch_id
HAVING COUNT(*) >= 30
ORDER BY receipts_over_5000 DESC;

-- ############ 4. JOIN ############

-- [Q29] INNER JOIN (3 кесте): ең ірі 10 чек — филиал мен сатушы аты-жөнімен
SELECT s.sale_id, b.branch_name, e.full_name AS seller, s.total_amount
FROM sales s
INNER JOIN branches b ON b.branch_id = s.branch_id
INNER JOIN employees e ON e.employee_id = s.employee_id
WHERE s.status = 'completed'
ORDER BY s.total_amount DESC
LIMIT 10;

-- [Q30] INNER JOIN (4 кесте): TOP-10 ең көп сатылатын препарат
SELECT m.trade_name, m.strength, SUM(si.quantity) AS units_sold, SUM(si.quantity * si.unit_price) AS revenue
FROM sale_items si
INNER JOIN sales s ON s.sale_id = si.sale_id
INNER JOIN medicine_batches b ON b.batch_id = si.batch_id
INNER JOIN medicines m ON m.medicine_id = b.medicine_id
WHERE s.status = 'completed'
GROUP BY m.medicine_id, m.trade_name, m.strength
ORDER BY units_sold DESC, revenue DESC
LIMIT 10;

-- [Q31] INNER JOIN (5 кесте): санаттар бойынша қойма қалдығының құны
SELECT c.category_name, SUM(i.quantity) AS units, SUM(i.quantity * b.purchase_price) AS stock_value
FROM inventory i
INNER JOIN medicine_batches b ON b.batch_id = i.batch_id
INNER JOIN medicines m ON m.medicine_id = b.medicine_id
INNER JOIN categories c ON c.category_id = m.category_id
INNER JOIN manufacturers mf ON mf.manufacturer_id = m.manufacturer_id
WHERE i.quantity > 0
GROUP BY c.category_name
ORDER BY stock_value DESC;

-- [Q32] LEFT JOIN: ешқашан сатып алмаған клиенттер
SELECT c.customer_id, c.full_name, c.city, c.registered_at
FROM customers c
LEFT JOIN sales s ON s.customer_id = c.customer_id
WHERE s.sale_id IS NULL
ORDER BY c.registered_at
LIMIT 15;

-- [Q33] LEFT JOIN (3 кесте): бір рет те сатылмаған препараттар (баяу қозғалатын ассортимент)
SELECT m.medicine_id, m.trade_name, m.strength, m.retail_price
FROM medicines m
LEFT JOIN medicine_batches b ON b.medicine_id = m.medicine_id
LEFT JOIN sale_items si ON si.batch_id = b.batch_id
WHERE si.sale_item_id IS NULL
GROUP BY m.medicine_id, m.trade_name, m.strength, m.retail_price
ORDER BY m.retail_price DESC
LIMIT 15;

-- [Q34] RIGHT JOIN: сатылымы жоқ қызметкерлер
SELECT e.employee_id, e.full_name, e.role, COUNT(s.sale_id) AS receipts
FROM sales s
RIGHT JOIN employees e ON e.employee_id = s.employee_id
GROUP BY e.employee_id, e.full_name, e.role
HAVING COUNT(s.sale_id) = 0
ORDER BY e.role, e.employee_id;

-- [Q35] FULL OUTER JOIN (LEFT JOIN + UNION + RIGHT JOIN): өндірушілер ↔ препараттар (екі жақтағы сәйкессіздікті көрсетеді)
SELECT mf.manufacturer_name, m.trade_name
FROM manufacturers mf
LEFT JOIN medicines m ON m.manufacturer_id = mf.manufacturer_id
WHERE m.medicine_id IS NULL
UNION
SELECT mf.manufacturer_name, m.trade_name
FROM manufacturers mf
RIGHT JOIN medicines m ON m.manufacturer_id = mf.manufacturer_id
WHERE mf.manufacturer_id IS NULL
ORDER BY 1;

-- [Q36] FULL OUTER JOIN (UNION): санаттар ↔ препараттар, әр санаттағы препарат саны (бос санаттарды қоса)
SELECT c.category_name, COUNT(m.medicine_id) AS medicines
FROM categories c LEFT JOIN medicines m ON m.category_id = c.category_id
GROUP BY c.category_name
UNION
SELECT c.category_name, COUNT(m.medicine_id)
FROM categories c RIGHT JOIN medicines m ON m.category_id = c.category_id
GROUP BY c.category_name
ORDER BY 2, 1;

-- [Q37] M:M JOIN (3 кесте): құрамында екі және одан көп әсер етуші зат бар препараттар
SELECT m.trade_name, m.strength, COUNT(a.substance_id) AS substances,
       MIN(a.inn_name) AS first_substance, MAX(a.inn_name) AS last_substance
FROM medicines m
JOIN medicine_substances ms ON ms.medicine_id = m.medicine_id
JOIN active_substances a ON a.substance_id = ms.substance_id
GROUP BY m.medicine_id, m.trade_name, m.strength
HAVING COUNT(a.substance_id) >= 2
ORDER BY m.trade_name;

-- [Q38] LEFT JOIN: барлық филиалдар бойынша түсім (сатылымы жоқ филиал да көрінеді)
SELECT b.branch_name, b.city, COUNT(s.sale_id) AS receipts, COALESCE(SUM(s.total_amount), 0) AS revenue
FROM branches b
LEFT JOIN sales s ON s.branch_id = b.branch_id AND s.status = 'completed'
GROUP BY b.branch_id, b.branch_name, b.city
ORDER BY revenue DESC;

-- [Q39] JOIN (5 кесте): мерзімі өтіп кеткен, бірақ қалдығы бар препараттар (жазып тастауға жатады)
SELECT br.branch_name, m.trade_name, mb.batch_number, mb.expiry_date, i.quantity,
       i.quantity * mb.purchase_price AS loss_amount
FROM inventory i
JOIN warehouses w ON w.warehouse_id = i.warehouse_id
JOIN branches br ON br.branch_id = w.branch_id
JOIN medicine_batches mb ON mb.batch_id = i.batch_id
JOIN medicines m ON m.medicine_id = mb.medicine_id
WHERE i.quantity > 0 AND mb.expiry_date < CURRENT_DATE
ORDER BY loss_amount DESC
LIMIT 15;

-- [Q40] JOIN (5 кесте): мерзімі өтуге жақын (90 күн) препараттар тізімі
SELECT br.branch_name, m.trade_name, mb.batch_number, mb.expiry_date,
       (mb.expiry_date - CURRENT_DATE) AS days_left, i.quantity
FROM inventory i
JOIN warehouses w ON w.warehouse_id = i.warehouse_id
JOIN branches br ON br.branch_id = w.branch_id
JOIN medicine_batches mb ON mb.batch_id = i.batch_id
JOIN medicines m ON m.medicine_id = mb.medicine_id
WHERE i.quantity > 0 AND mb.expiry_date BETWEEN CURRENT_DATE AND CURRENT_DATE + 90
ORDER BY days_left, i.quantity DESC
LIMIT 15;

-- [Q41] JOIN + GROUP BY: филиалдар бойынша тапшылық (қалдық минималды деңгейден төмен, мерзімі өтпеген партиялар)
SELECT br.branch_name, COUNT(*) AS short_positions, SUM(i.min_quantity - i.quantity) AS units_to_order
FROM inventory i
JOIN warehouses w ON w.warehouse_id = i.warehouse_id
JOIN branches br ON br.branch_id = w.branch_id
JOIN medicine_batches mb ON mb.batch_id = i.batch_id
WHERE w.warehouse_type = 'sales_floor'
  AND i.quantity < i.min_quantity
  AND mb.expiry_date > CURRENT_DATE
GROUP BY br.branch_id, br.branch_name
ORDER BY short_positions DESC;

-- [Q42] JOIN: сатылымдағы рецептілер — дәрігер, клиент және препарат (4 кесте)
SELECT p.rx_number, c.full_name AS patient, m.trade_name, si.quantity
FROM prescriptions p
JOIN customers c ON c.customer_id = p.customer_id
JOIN sales s ON s.prescription_id = p.prescription_id
JOIN sale_items si ON si.sale_id = s.sale_id
JOIN medicine_batches mb ON mb.batch_id = si.batch_id
JOIN medicines m ON m.medicine_id = mb.medicine_id
WHERE m.requires_prescription = TRUE
ORDER BY p.issue_date DESC
LIMIT 10;

-- ############ 5. CASE WHEN ############

-- [Q43] CASE: партиялардың жарамдылық мерзімі бойынша статусы
SELECT CASE
         WHEN b.expiry_date < CURRENT_DATE THEN '1. Мерзімі өткен'
         WHEN b.expiry_date <= CURRENT_DATE + 90 THEN '2. 90 күн ішінде бітеді'
         WHEN b.expiry_date <= CURRENT_DATE + 180 THEN '3. 91-180 күн'
         ELSE '4. 180 күннен артық'
       END AS expiry_status,
       COUNT(*) AS batches, SUM(i.quantity) AS units
FROM medicine_batches b
JOIN inventory i ON i.batch_id = b.batch_id
WHERE i.quantity > 0
GROUP BY 1
ORDER BY 1;

-- [Q44] CASE: клиенттерді жұмсаған сомасына қарай сегменттеу
SELECT customer_id, SUM(total_amount) AS spent,
       CASE
         WHEN SUM(total_amount) >= 40000 THEN 'VIP'
         WHEN SUM(total_amount) >= 15000 THEN 'Тұрақты'
         ELSE 'Жаңа/кездейсоқ'
       END AS segment
FROM sales
WHERE status = 'completed' AND customer_id IS NOT NULL
GROUP BY customer_id
ORDER BY spent DESC
LIMIT 15;

-- [Q45] CASE: препараттарды баға сегменті бойынша жіктеу және әр сегменттің саны
SELECT CASE
         WHEN retail_price < 1000 THEN 'Бюджеттік'
         WHEN retail_price < 5000 THEN 'Орта'
         ELSE 'Жоғары баға'
       END AS price_segment,
       COUNT(*) AS medicines, ROUND(AVG(retail_price), 0) AS avg_price
FROM medicines
GROUP BY 1
ORDER BY avg_price;

-- [Q46] CASE: сатушыға бонус есептеу (сатылым көлеміне қарай 2026 жылы)
SELECT e.employee_id, e.full_name, SUM(s.total_amount) AS revenue,
       CASE
         WHEN SUM(s.total_amount) >= 100000 THEN ROUND(SUM(s.total_amount) * 0.03, 2)
         WHEN SUM(s.total_amount) >= 50000  THEN ROUND(SUM(s.total_amount) * 0.02, 2)
         ELSE 0
       END AS bonus
FROM employees e
JOIN sales s ON s.employee_id = e.employee_id
WHERE s.status = 'completed' AND s.sale_date >= '2026-01-01'
GROUP BY e.employee_id, e.full_name
ORDER BY revenue DESC
LIMIT 12;

-- [Q47] CASE: қойма позицияларының статусы (тапшылық / аз / қалыпты)
SELECT CASE
         WHEN i.quantity = 0 THEN 'Таусылған'
         WHEN i.quantity < i.min_quantity THEN 'Минимумнан төмен'
         ELSE 'Қалыпты'
       END AS stock_status,
       COUNT(*) AS positions
FROM inventory i
JOIN warehouses w ON w.warehouse_id = i.warehouse_id
WHERE w.warehouse_type = 'sales_floor'
GROUP BY 1
ORDER BY positions DESC;

-- ############ 6. ДЕРЕКТЕРДІ БАСҚАРУ (UPDATE, DELETE, ALTER TABLE, DROP TABLE) ############
-- Ескерту: бұл бөлім барлық талдау сұраныстарынан кейін орындалады, өйткені деректерді өзгертеді.

-- [Q48] ALTER TABLE №1: клиентке электрондық пошта бағанын қосу
ALTER TABLE customers ADD COLUMN email VARCHAR(100);

-- [Q49] ALTER TABLE №2: препаратқа сақтау шарты бағанын қосу
ALTER TABLE medicines ADD COLUMN storage_condition VARCHAR(30) NOT NULL DEFAULT 'до 25 °C';

-- [Q50] UPDATE №1: Тыныс алу санатындағы препараттардың бағасын 5%-ға көтеру (индексация)
UPDATE medicines
SET retail_price = ROUND(retail_price * 1.05, 2)
WHERE category_id = (SELECT category_id FROM categories WHERE atc_group = 'R');

-- [Q51] CREATE TABLE AS: жазып тастау алдында шығынды уақытша кестеге сақтау
CREATE TABLE tmp_expired_writeoff AS
SELECT i.inventory_id, i.warehouse_id, i.batch_id, i.quantity, i.quantity * b.purchase_price AS loss_amount
FROM inventory i
JOIN medicine_batches b ON b.batch_id = i.batch_id
WHERE b.expiry_date < CURRENT_DATE AND i.quantity > 0;

-- [Q52] жазып тастаудың жалпы шығыны
SELECT COUNT(*) AS positions, SUM(quantity) AS units, SUM(loss_amount) AS total_loss
FROM tmp_expired_writeoff;

-- [Q53] UPDATE №2: мерзімі өткен партиялардың қалдығын нөлге теңестіру (жазып тастау)
UPDATE inventory
SET quantity = 0, last_updated = CURRENT_DATE
WHERE quantity > 0
  AND batch_id IN (SELECT batch_id FROM medicine_batches WHERE expiry_date < CURRENT_DATE);

-- [Q54] DELETE: ешқандай сатылымы мен рецепті жоқ, лояльдік картасы жоқ ескі клиенттерді жою
DELETE FROM customers
WHERE has_loyalty_card = FALSE
  AND registered_at < '2025-06-01'
  AND customer_id NOT IN (SELECT customer_id FROM sales WHERE customer_id IS NOT NULL)
  AND customer_id NOT IN (SELECT customer_id FROM prescriptions);

-- [Q55] DROP TABLE: уақытша кестені жою
DROP TABLE tmp_expired_writeoff;

-- [Q56] Тексеру: жазып тастаудан кейін мерзімі өткен қалдық қалмағанын көрсету
SELECT COUNT(*) AS expired_positions_left
FROM inventory i
JOIN medicine_batches b ON b.batch_id = i.batch_id
WHERE i.quantity > 0 AND b.expiry_date < CURRENT_DATE;
