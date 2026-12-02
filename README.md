# Case16-Pharmacy-Project
ҚАЗАҚСТАН РЕСПУБЛИКАСЫ ҒЫЛЫМ ЖӘНЕ ЖОҒАРЫ БІЛІМ
МИНИСТРЛІГІ
М.Тынышбаев атындағы ALT Университет
Техникалық мектеп “Энергетика және цифрлық технологиялар”
Энергетика депортаменті “Ақпараттық-коммуникациялық технологиялар”
 

                                                       
Case 16. PHARMACY MANAGEMENT SYSTEM
 
Пәні: «SQL»
 
                                                           
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
Орындаған:Ортай Бексултан                        
                                                            Қабылдаған:Зұпар Абдрахман                    
 
 
Алматы 2026
1. Бизнес-сценарийді зерттеу
1.1 Модельденетін ұйым
Жұмыста Қазақстанның жеті қаласында (Астана, Алматы, Шымкент, Қарағанды, Ақтөбе, Атырау, Павлодар) жұмыс істейтін, 12 филиалы бар «DariLife» шартты дәріхана желісі қарастырылады. Желінің атауы мен барлық клиенттік және қаржылық деректері оқу мақсатында ойдан құрастырылған, ал препараттардың атаулары, дәрілік түрлері, дозалары және ATC кодтары нақты анықтамалықтарға сәйкес алынған. Әр филиалда сауда залының қоймасы бар, ал Астана мен Алматыда қосымша орталық қойма орналасқан, сондықтан барлығы 14 қойма модельденді. Ассортиментте 95 препарат позициясы, 87 әсер етуші зат, 30 өндіруші және 12 көтерме жеткізуші бар.
1.2 Салалық контекст
Қазақстанның бөлшек фармацевтикалық нарығы 2025 жылы 667,7 млрд теңгеге жетіп, жыл бойы 14,7 %-ға өсті [3]. PharmXplorer деректері бойынша 2025 жылдың бірінші жартыжылдығында нарықтың 77 %-ын дәріхана желілері иеленді, қалған бөлігі дара дәріханаларға тиесілі [4]. Ең ірі желі 471 дәріханадан тұрады [3]. Сонымен қатар фармацевтикалық өнім бағасы 2025 жылы 13,6 %-ға өсті [5]. Басқа талдамалық шолуда сол жылғы бөлшек сатылым 754,7 млрд теңге деп бағаланады [6]; екі көрсеткіштің айырмашылығы есептеу әдістемесінің әртүрлілігімен түсіндірілуі мүмкін. Нарық өсіп, бағалар көтерілген жағдайда көп филиалды желі үшін қор мен мерзімді дәл есепке алу тікелей қаржылық мәселеге айналады.
1.3 Проблемалық аймақтар
Жобада дәріхана қызметіне тән бес мәселе анықталды және әрқайсысы деректер құрылымында шешім тапты.
Партиялық есеп. Дәрі бір атаумен келгенімен, әртүрлі сериялардың жарамдылық мерзімі әртүрлі болады. Қоймадағы препарат санын жалпы көрсету жеткіліксіз, себебі бір атаудың ішінде мерзімі өткен және өтпеген серия бір мезгілде тұруы мүмкін. Сондықтан қалдық, сатып алу және сатылым позициялары препаратқа емес, партияға байланған (medicine_batches, inventory, purchase_items, sale_items). FEFO (First Expired, First Out) қағидасы бойынша мерзімі ертерек бітетін партия бірінші сатылады [7].
Мерзімі жақындаған препараттар. Халықаралық ұсынымдарда мерзімі аяқталуға жақын препараттар үшін үш ай [13] немесе алты ай [14] шегі қолданылады. Жобада 90 күн шегі таңдалды, ал мерзімі өткен қалдық жеке бақыланады және есептен шығару операциясымен жабылады.
Рецептурлық сатылым. Рецептпен ғана босатылатын препараттар «Халық денсаулығы және денсаулық сақтау жүйесі туралы» 2020 жылғы 7 шілдедегі № 360-VI ҚРЗ Кодексіне [9] және рецепттерді жазу, есепке алу және сақтау қағидаларына [8] сүйенеді. Деректер қорында рецепт жеке кесте (prescriptions) ретінде сақталады, ал рецептурлық препарат бар сатылым міндетті түрде рецептке сілтейді. Бұл ереже тестілік деректерде толық сақталған (6-бөлім).
Қайтарудың шектелуі. Қазақстанда дәрілік заттар мен медициналық бұйымдар тұтынушылардың құқықтарын қорғау туралы заңға сәйкес жалпы тәртіппен айырбасқа және қайтаруға жатпайды [11]; бұған жарамдылық мерзімі өткен немесе сатып алушы ақау тапқан жағдайлар ғана ерекшелік болып табылады [10]. Осыған байланысты returns.reason бағанында тек defect, expired және recall мәндері рұқсат етілген (CHECK шектеуі), ал қайтарылған тауар қалдыққа қайта қосылмайды.
Қор деңгейінің теңгерімі. Бір желі ішінде бір препарат филиалда таусылып, орталық қоймада мерзімі өтіп бара жатуы мүмкін. Мұны анықтау үшін inventory кестесінде қойма мен партия бойынша қалдық пен минималды қауіпсіз деңгей (min_quantity) сақталады. Жалпы сапа талаптары Надлежащая аптечная практика (GPP) стандартына сәйкес қарастырылды [12].
1.4 Мақсат пен міндеттер
Жобаның мақсаты: дәріхана желісінің сатып алу, қоймалау, сатылым, рецепт және қайтару процестерін үшінші қалыпты формаға (3NF) келтірілген реляциялық моделде сипаттап, басшылыққа арналған аналитикалық есептерді SQL арқылы алу. Міндеттер: (1) ERD жобалау; (2) DDL жазу; (3) өзара байланысты тестілік деректер жинағын құру; (4) 56 нөмірленген сұранысты орындау; (5) нәтижелер негізінде 10 бизнес-қорытынды мен ұсыныс дайындау.
2. Әдіснамалық негіз
2.1 ATC жіктемесі
Препараттарды жүйелеу үшін Дүниежүзілік денсаулық сақтау ұйымының ATC (Anatomical Therapeutic Chemical) жіктемесі қолданылды. Жүйеде әсер етуші заттар бес деңгейлі иерархияға бөлінеді: бірінші деңгейде 14 негізгі анатомиялық немесе фармакологиялық топ, екінші деңгейде терапиялық топшасы, үшінші және төртінші деңгейде химиялық, фармакологиялық немесе терапиялық топшалар, бесінші деңгейде химиялық зат орналасады [1, 2]. Мысалы, метформин A10BA02 кодымен жіктеледі: A — асқорыту жолы және зат алмасу, A10 — қант диабетінде қолданылатын препараттар, A10BA — бигуанидтер [2]. Жобада categories кестесі ATC-тің 14 негізгі тобын түгел қамтиды, ал active_substances.atc_code бағанында бесінші деңгейдегі код сақталады. Құрамдас препараттарда жеке ATC коды жоқ компонент (мысалы, клавулан қышқылы) болуы мүмкін, сондықтан бұл баған бос мәнге рұқсат береді.
2.2 Нормализация тәсілі
Модель бірінші қалыпты форманы (барлық бағандар атомарлы, қайталанатын топтар жоқ), екінші форманы (құрама кілті бар кестелерде кілттен тыс баған жоқ немесе барлығы толық тәуелді) және үшінші форманы (транзитивті тәуелділік жоқ) қанағаттандыру үшін құрылды. Бір ғана жұмсартылған жағдай бар: sales.total_amount туынды шама болғанымен, есеп жылдамдығы үшін сақталады және чек позициялары мен жеңілдікке қатысты сәйкестігі арнайы тексеріледі (6-бөлім).
3. Деректер қорын жобалау
3.1 Логикалық құрылым
Деректер қоры 20 кестеден және 122 бағаннан тұрады. Кестелер үш қабатқа бөлінген: анықтамалықтар (6), негізгі объектілер (6) және транзакциялық кестелер (8). Тапсырмада міндетті көрсетілген 16 кестенің барлығы (medicines, categories, manufacturers, suppliers, branches, warehouses, medicine_batches, inventory, purchases, purchase_items, sales, sale_items, customers, payments, returns, return_items) енгізілді. Оларға төрт кесте қосылды: active_substances және medicine_substances (препараттың әсер етуші заттармен M:M байланысы), prescriptions (рецептурлық сатылымды тіркеу) және employees (сатуды және қайтаруды рәсімдеген қызметкер).
3.2 Негізгі жобалау шешімдері
Шешім
Негіздеме
Партия деңгейіндегі есеп
Серия мен жарамдылық мерзімі medicine_batches кестесінде тұрады. inventory кестесінде (warehouse_id, batch_id) жұбы бірегей, ал sale_items әрбір сатылған данасының қай партиядан шыққанын көрсетеді. Осы арқылы сатылған препараттың сериясын кері бақылауға (recall жағдайында) болады.
Баға тарихы
medicines.retail_price — ағымдағы баға, ал sale_items.unit_price сату сәтіндегі бағаны сақтайды. Баға өзгергенде бұрынғы чектер өзгермейді.
Көп-көпке байланыс
Бір препарат бірнеше әсер етуші затты қамтуы, бір зат бірнеше препаратта кездесуі мүмкін (мысалы, Аугментин құрамында амоксициллин мен клавулан қышқылы). Байланыс medicine_substances аралық кестесі арқылы құрылған, бірінші кілті құрама (medicine_id, substance_id).
Бөлек төлем кестесі
Бір чекке бірнеше төлем (аралас төлем) немесе сәтсіз әрекет келуі мүмкін, сондықтан payments кестесі sales кестесімен 1:M байланыста.
Ішінара қайтару
returns — қайтару құжаты, return_items — қай позиция мен қанша дана қайтарылғаны. Бір чектен бірнеше позицияны не бір позицияның бір бөлігін қайтаруға болады.
Тізімдер CHECK арқылы
Төлем тәсілі, күйлер, лауазым сияқты аз өзгеретін тізімдер жеке анықтамалық кесте емес, CHECK (… IN (…)) шектеуімен берілді. Бұл JOIN санын азайтады, ал тізім өзгерсе, тек шектеуді жаңарту жеткілікті.
3.3 Байланыс типтері
Сұлбада 25 сыртқы кілт бар. Негізгі 1:M байланыстар: categories және manufacturers → medicines, medicines → medicine_batches, suppliers → purchases → purchase_items, branches → warehouses, employees, sales, customers → prescriptions және sales, prescriptions → sales, sales → sale_items, payments, returns, returns → return_items. Көп-көпке байланыс — medicines ↔ active_substances (medicine_substances арқылы). Партия мен қойма арасындағы inventory кестесі де аралық кесте рөлін атқарады: бір партия бірнеше қоймада, бір қоймада көп партия тұра алады.
3.4 Шектеулер
Түрі
Саны
Мысалдар
PRIMARY KEY
20
Әр кестеде бір, medicine_substances кестесінде құрама кілт
FOREIGN KEY
25
Барлық байланыс; ON DELETE CASCADE тек бөлшек (detail) кестелерде: purchase_items, sale_items, return_items, medicine_substances
NOT NULL
97
Кілттік және міндетті атрибуттар
UNIQUE
17
customers.phone, prescriptions.rx_number, purchases.invoice_no, suppliers.bin_number, (medicine_id, batch_number), (warehouse_id, batch_id), (sale_id, batch_id) және т.б.
DEFAULT
24
Күй мәндері (completed, received, paid), has_loyalty_card = FALSE, CURRENT_DATE, payment_terms_days = 14
CHECK
30
Баға мен саны > 0, quantity ≥ 0, expiry_date > manufacture_date, discount_pct 0–30, valid_until ≥ issue_date, күй тізімдері
INDEX
5
expiry_date, sale_date, branch_id, sale_items.batch_id, inventory.batch_id
 
4. ERD диаграммасы

Сурет 1. Деректер қорының ERD диаграммасы. Жасыл — анықтамалықтар, көк — негізгі объектілер, қызғылт сары — транзакциялық кестелер. Сызық басындағы жалғыз белгі «бір» жағын, үш тармақты белгі «көп» жағын білдіреді; PK — бастапқы кілт, FK — сыртқы кілт. Диаграмма сұлбадан автоматты түрде құрылды (SERIAL түрі «integer» ретінде көрінеді).

5. Кестелер сөздігі
Төмендегі жиынтық кестеде әр кестенің міндеті және жазба саны, одан кейін барлық бағандар тізімі берілген.
№
Кесте
Міндеті
Жазба саны
1
categories
Дәрі санаттары (ATC бірінші деңгейі)
14
2
manufacturers
Препарат өндірушілері
30
3
suppliers
Көтерме жеткізушілер
12
4
branches
Дәріхана филиалдары
12
5
warehouses
Қоймалар: сауда залы және орталық қойма
14
6
employees
Филиал қызметкерлері
60
7
customers
Клиенттер базасы
220
8
active_substances
Әсер етуші заттар анықтамалығы (INN)
87
9
medicines
Препараттар каталогы
95
10
medicine_substances
Препарат пен әсер етуші зат байланысы (M:M)
101
11
purchases
Жеткізушіден сатып алу құжаттары
338
12
medicine_batches
Препарат партиялары (сериялары)
282
13
purchase_items
Сатып алу құжатының позициялары
676
14
inventory
Қойма қалдығы (қойма мен партия бойынша)
608
15
prescriptions
Рецепттер
134
16
sales
Сатылым чектері
587
17
sale_items
Чек позициялары
1419
18
payments
Төлемдер
635
19
returns
Қайтарулар
44
20
return_items
Қайтару позициялары
58
 
5.1 categories — Дәрі санаттары (ATC бірінші деңгейі)
Баған
Түрі
Шектеу
Сипаттамасы
category_id
serial
PK
Бірегей идентификатор
category_name
varchar(80)
NOT NULL
Санат атауы
atc_group
char(1)
NOT NULL
ATC негізгі тобының латын әрпі
description
varchar(200)
 
Санаттың қысқаша сипаттамасы
typical_storage
varchar(40)
NOT NULL
Әдеттегі сақтау шарты
5.2 manufacturers — Препарат өндірушілері
Баған
Түрі
Шектеу
Сипаттамасы
manufacturer_id
serial
PK
Бірегей идентификатор
manufacturer_name
varchar(100)
NOT NULL
Өндіруші атауы
country
varchar(60)
NOT NULL
Тіркелген елі
gmp_certified
boolean
NOT NULL
GMP сертификаты бар ма
is_local
boolean
NOT NULL
Қазақстандық өндіруші белгісі
5.3 suppliers — Көтерме жеткізушілер
Баған
Түрі
Шектеу
Сипаттамасы
supplier_id
serial
PK
Бірегей идентификатор
supplier_name
varchar(100)
NOT NULL
Жеткізуші атауы
bin_number
char(12)
NOT NULL
Бизнес-сәйкестендіру нөмірі (12 таңба)
contact_phone
varchar(20)
NOT NULL
Байланыс телефоны
city
varchar(50)
NOT NULL
Орналасқан қаласы
payment_terms_days
smallint
NOT NULL
Төлем мерзімі (күн)
is_active
boolean
NOT NULL
Жұмыс істеп тұрғанын көрсетеді
5.4 branches — Дәріхана филиалдары
Баған
Түрі
Шектеу
Сипаттамасы
branch_id
serial
PK
Бірегей идентификатор
branch_name
varchar(80)
NOT NULL
Филиал атауы
city
varchar(50)
NOT NULL
Қала
address
varchar(150)
NOT NULL
Мекенжай
phone
varchar(20)
NOT NULL
Телефон
opened_date
date
NOT NULL
Ашылған күні
is_24h
boolean
NOT NULL
Тәулік бойы жұмыс істейді
5.5 warehouses — Қоймалар: сауда залы және орталық қойма
Баған
Түрі
Шектеу
Сипаттамасы
warehouse_id
serial
PK
Бірегей идентификатор
branch_id
int
FK, NOT NULL
Сілтеме: branches
warehouse_name
varchar(80)
NOT NULL
Қойма атауы
warehouse_type
varchar(15)
NOT NULL
Түрі: central / sales_floor / cold_storage
capacity_units
int
NOT NULL
Сыйымдылық (бірлік)
max_temp_c
smallint
NOT NULL
Рұқсат етілген ең жоғары температура, °C
5.6 employees — Филиал қызметкерлері
Баған
Түрі
Шектеу
Сипаттамасы
employee_id
serial
PK
Бірегей идентификатор
branch_id
int
FK, NOT NULL
Сілтеме: branches
full_name
varchar(100)
NOT NULL
Аты-жөні
role
varchar(20)
NOT NULL
Лауазымы (pharmacist, senior_pharmacist, cashier, manager)
hire_date
date
NOT NULL
Жұмысқа қабылданған күні
salary
numeric(10,2)
NOT NULL
Айлық жалақы, теңге
is_active
boolean
NOT NULL
Қазір жұмыс істейді
5.7 customers — Клиенттер базасы
Баған
Түрі
Шектеу
Сипаттамасы
customer_id
serial
PK
Бірегей идентификатор
full_name
varchar(100)
NOT NULL
Аты-жөні
phone
varchar(20)
NOT NULL
Телефон (бірегей)
birth_date
date
 
Туған күні
gender
char(1)
 
Жынысы (M/F)
city
varchar(50)
NOT NULL
Тұрған қаласы
registered_at
date
NOT NULL
Тіркелген күні
has_loyalty_card
boolean
NOT NULL
Лояльдік картасы бар
5.8 active_substances — Әсер етуші заттар анықтамалығы (INN)
Баған
Түрі
Шектеу
Сипаттамасы
substance_id
serial
PK
Бірегей идентификатор
inn_name
varchar(80)
NOT NULL
Халықаралық патенттелмеген атауы
atc_code
varchar(7)
 
ATC коды (жеке коды жоқ компонентте бос)
is_controlled
boolean
NOT NULL
Бақыланатын зат белгісі
5.9 medicines — Препараттар каталогы
Баған
Түрі
Шектеу
Сипаттамасы
medicine_id
serial
PK
Бірегей идентификатор
category_id
int
FK, NOT NULL
Сілтеме: categories
manufacturer_id
int
FK, NOT NULL
Сілтеме: manufacturers
trade_name
varchar(100)
NOT NULL
Саудалық атауы
dosage_form
varchar(30)
NOT NULL
Дәрілік түрі
strength
varchar(30)
NOT NULL
Дозасы
pack_size
smallint
NOT NULL
Қаптамадағы бірлік саны
requires_prescription
boolean
NOT NULL
Рецептпен ғана беріледі
retail_price
numeric(10,2)
NOT NULL
Бөлшек баға, теңге
shelf_life_months
smallint
NOT NULL
Нормативтік жарамдылық мерзімі, ай
5.10 medicine_substances — Препарат пен әсер етуші зат байланысы (M:M)
Баған
Түрі
Шектеу
Сипаттамасы
medicine_id
int
PK, FK
Сілтеме: medicines
substance_id
int
PK, FK
Сілтеме: active_substances
5.11 purchases — Жеткізушіден сатып алу құжаттары
Баған
Түрі
Шектеу
Сипаттамасы
purchase_id
serial
PK
Бірегей идентификатор
supplier_id
int
FK, NOT NULL
Сілтеме: suppliers
warehouse_id
int
FK, NOT NULL
Сілтеме: warehouses
invoice_no
varchar(20)
NOT NULL
Жүкқұжат нөмірі
purchase_date
date
NOT NULL
Құжат күні
status
varchar(12)
NOT NULL
Күйі: ordered / received / cancelled
total_amount
numeric(12,2)
NOT NULL
Құжат сомасы, теңге
5.12 medicine_batches — Препарат партиялары (сериялары)
Баған
Түрі
Шектеу
Сипаттамасы
batch_id
serial
PK
Бірегей идентификатор
medicine_id
int
FK, NOT NULL
Сілтеме: medicines
batch_number
varchar(20)
NOT NULL
Өндіруші берген серия нөмірі
manufacture_date
date
NOT NULL
Өндірілген күні
expiry_date
date
NOT NULL
Жарамдылық мерзімінің соңы
purchase_price
numeric(10,2)
NOT NULL
Партияның сатып алу бағасы
5.13 purchase_items — Сатып алу құжатының позициялары
Баған
Түрі
Шектеу
Сипаттамасы
purchase_item_id
serial
PK
Бірегей идентификатор
purchase_id
int
FK, NOT NULL
Сілтеме: purchases
batch_id
int
FK, NOT NULL
Сілтеме: medicine_batches
quantity
int
NOT NULL
Қабылданған саны
unit_cost
numeric(10,2)
NOT NULL
Бірлік құны
5.14 inventory — Қойма қалдығы (қойма мен партия бойынша)
Баған
Түрі
Шектеу
Сипаттамасы
inventory_id
serial
PK
Бірегей идентификатор
warehouse_id
int
FK, NOT NULL
Сілтеме: warehouses
batch_id
int
FK, NOT NULL
Сілтеме: medicine_batches
quantity
int
NOT NULL
Ағымдағы қалдық
min_quantity
int
NOT NULL
Минималды қауіпсіз деңгей
last_updated
date
NOT NULL
Соңғы өзгерген күні
5.15 prescriptions — Рецепттер
Баған
Түрі
Шектеу
Сипаттамасы
prescription_id
serial
PK
Бірегей идентификатор
customer_id
int
FK, NOT NULL
Сілтеме: customers
rx_number
varchar(20)
NOT NULL
Рецепт нөмірі (бірегей)
doctor_name
varchar(100)
NOT NULL
Дәрігердің аты-жөні
medical_org
varchar(120)
NOT NULL
Медициналық ұйым
issue_date
date
NOT NULL
Берілген күні
valid_until
date
NOT NULL
Жарамдылық мерзімі
5.16 sales — Сатылым чектері
Баған
Түрі
Шектеу
Сипаттамасы
sale_id
serial
PK
Бірегей идентификатор
branch_id
int
FK, NOT NULL
Сілтеме: branches
employee_id
int
FK, NOT NULL
Сілтеме: employees
customer_id
int
FK
Сілтеме: customers
prescription_id
int
FK
Сілтеме: prescriptions
sale_date
timestamp
NOT NULL
Сатылған уақыты
discount_pct
numeric(4,1)
NOT NULL
Жеңілдік пайызы (0–30)
total_amount
numeric(12,2)
NOT NULL
Жеңілдікпен есептелген сома
status
varchar(12)
NOT NULL
Күйі: completed / cancelled / refunded
5.17 sale_items — Чек позициялары
Баған
Түрі
Шектеу
Сипаттамасы
sale_item_id
serial
PK
Бірегей идентификатор
sale_id
int
FK, NOT NULL
Сілтеме: sales
batch_id
int
FK, NOT NULL
Сілтеме: medicine_batches
quantity
int
NOT NULL
Сатылған саны
unit_price
numeric(10,2)
NOT NULL
Сату сәтіндегі бағасы
5.18 payments — Төлемдер
Баған
Түрі
Шектеу
Сипаттамасы
payment_id
serial
PK
Бірегей идентификатор
sale_id
int
FK, NOT NULL
Сілтеме: sales
payment_method
varchar(10)
NOT NULL
Төлем тәсілі: cash / card / kaspi / transfer
amount
numeric(12,2)
NOT NULL
Сомасы
paid_at
timestamp
NOT NULL
Төлем уақыты
status
varchar(10)
NOT NULL
Күйі: paid / pending / failed / refunded
5.19 returns — Қайтарулар
Баған
Түрі
Шектеу
Сипаттамасы
return_id
serial
PK
Бірегей идентификатор
sale_id
int
FK, NOT NULL
Сілтеме: sales
employee_id
int
FK, NOT NULL
Сілтеме: employees
return_date
date
NOT NULL
Қайтару күні
reason
varchar(10)
NOT NULL
Себебі: defect / expired / recall
refund_amount
numeric(12,2)
NOT NULL
Қайтарылған сома
5.20 return_items — Қайтару позициялары
Баған
Түрі
Шектеу
Сипаттамасы
return_item_id
serial
PK
Бірегей идентификатор
return_id
int
FK, NOT NULL
Сілтеме: returns
sale_item_id
int
FK, NOT NULL
Сілтеме: sale_items
quantity
int
NOT NULL
Қайтарылған саны
6. Тестілік деректер
Деректер Python тілінде жазылған генератормен жасалды, нәтижесі — INSERT INTO командаларынан тұратын 02_insert.sql файлы. Генератор уақыт бойынша жүреді: алдымен жеткізушілерден сатып алу құжаттары (2024 жылғы желтоқсаннан 2026 жылғы қараша аралығы) қойма қалдығын құрайды, содан кейін сатылымдар сол қалдықтан шегеріледі. Әрбір сатылымда FEFO бойынша мерзімі ең ерте бітетін, әлі өтпеген партия таңдалады; қалдығы жоқ партия сатылмайды; рецептурлық препарат тек рецепті бар және клиенті тіркелген чекте пайда болады; тыныс алу және микробқа қарсы препараттардың сатылымына қыс мезгілінде жоғары салмақ берілген. Қайтарулар тек ақау (defect), кері шақыру (recall) және мерзімі өткен (expired) себептерімен жасалды. Жалпы алғанда деректер ойдан құрастырылған, сондықтан сандық нәтижелерді нақты желінің көрсеткіші ретінде түсіндіруге болмайды.
Деректер тобы
Жазба саны
Талап
Күйі
Анықтамалықтар (categories, manufacturers, suppliers, branches, warehouses)
14 / 30 / 12 / 12 / 14
10–30
Орындалды
Клиенттер (customers)
220
100–300
Орындалды
Негізгі транзакциялар: сатылымдар (sales)
587
300–1000
Орындалды
Негізгі транзакциялар: сатып алулар (purchases)
338
300–1000
Орындалды
Операциялық бөлшектер: sale_items
1419
500–2000
Орындалды
Операциялық бөлшектер: purchase_items
676
500–2000
Орындалды
Төлемдер (payments)
635
200–700
Орындалды
Қосымша: prescriptions
134
30–200
Орындалды
Қосымша: returns / return_items
44 / 58
30–200
Орындалды
Қосымша: active_substances / medicine_substances
87 / 101
30–200
Орындалды
Қосымша: medicine_batches / inventory
282 / 608
—
Партия мен қалдық
Басқа: medicines / employees
95 / 60
—
Каталог, штат
 
Деректердің логикалық сәйкестігі жүктеуден кейін SQL арқылы тексерілді. Бес тексеру де нөл ауытқу берді: чек сомасы мен оның позициялары мен жеңілдігінің сәйкессіздігі — 0; чек күнінде мерзімі өткен партияны сату — 0; рецептсіз берілген рецептурлық препарат — 0; чек сомасы мен сәтті төлемдер қосындысының айырмасы — 0; теріс қалдық — 0. Сыртқы кілттерді тексеру (PRAGMA foreign_key_check) де бұзушылық таппады.
7. SQL аналитикасы
03_queries.sql файлында Q01–Q56 нөмірімен 56 бұйрық бар. Төмендегі кестеде тапсырмадағы ең төменгі талап пен орындалған көлем салыстырылған.
Модуль
Талап
Орындалды
1. Сүзу және шығару
8 (2-уі көп шартты)
9: Q01–Q09; көп шартты — Q01, Q04, Q07, Q08
2. Агрегаттау
5
6: Q10–Q15
3. GROUP BY
5
6: Q16–Q21
3. HAVING (WHERE + HAVING)
5
5: Q22–Q26; WHERE/HAVING салыстыруы — Q27, Q28
4. JOIN
8 (2-уі 3+ кесте)
14: Q29–Q42; INNER — Q29–Q31, Q37, Q39–Q42; LEFT — Q32, Q33, Q38; RIGHT — Q34; FULL OUTER (UNION) — Q35, Q36; 5 кестелі — Q31, Q39, Q40, Q41
5. CASE WHEN
4
5: Q43–Q47
6. UPDATE
2
2: Q50, Q53
6. DELETE
1
1: Q54
6. ALTER TABLE
2
2: Q48, Q49
6. DROP TABLE
1
1: Q55 (Q51-де құрылған уақытша кесте)
 
Пәннің нақты салалық сұрақтары (мерзімі өтуге жақын дәрілер тізімі, ең көп сатылатын препараттар, филиалдар бойынша тапшылық) Q40, Q30 және Q41 арқылы шешіледі. Деректерді өзгертетін Q48–Q56 бөлімі талдау сұраныстарынан кейін орындалуға тиіс: Q53 мерзімі өткен партиялардың қалдығын нөлге түсіреді, ал Q54 белсенді емес клиенттерді жояды.
8. Шектеулер
Біріншіден, деректер синтетикалық, сондықтан алынған қорытындылар әдістемелік мысал болып табылады. Екіншіден, мерзім бойынша сұраныстар (Q06, Q39, Q40, Q43, Q51, Q53, Q56) CURRENT_DATE мәніне байланысты және жүйе күні өзгергенде басқа нәтиже береді; бұл жұмыста нәтижелер 2026 жылғы 23 қарашаға есептелген. Үшіншіден, қайтарудың ҚР-дағы шарттары [10, 11] нормативтік актілердің өзгеруіне қарай жаңартылуы қажет, құжаттағы себептер тізімі қолданыстағы қағидаларды қайта тексеруді талап етеді. Төртіншіден, модельде қоймалар арасындағы орын ауыстыру, сақтандыру және баға тарихы сияқты кесте жоқ; олар келесі кезеңде қосылуы мүмкін.
9. Әдебиеттер мен дереккөздер
[1] WHO. Anatomical Therapeutic Chemical (ATC) Classification. https://www.who.int/tools/atc-ddd-toolkit/atc-classification
[2] WHO Collaborating Centre for Drug Statistics Methodology. ATC structure and principles. https://fhi.no/en/fi/who-collaborating-centre-for-drug-statistics-methodology/atcddd-handbook/atc/structure-and-principles
[3] Digital Business. Аптечный рынок на 668 млрд тенге: кто владеет крупнейшими сетями Казахстана. 04.06.2026. https://digitalbusiness.kz/2026-06-04/aptechniy-rinok-na-668-mlrd-tenge-kto-vladeet-krupneyshimi-setyami-kazahstana-gde-vi-pokupaete-lekarstva/
[4] Вестник Фармации. Свой среди своих. Обзор фармацевтического рынка Казахстана (PharmXplorer, 1-е полугодие 2025). https://pharmvestnik.ru/articles/Svoi-sredi-svoih-Obzor-farmacevticheskogo-rynka-Kazahstana.html
[5] Kapital.kz. За год фармпродукция в Казахстане подорожала на 13,6%. https://kapital.kz/economic/144266/za-god-farmprodukciya-v-kazahstane-podorozhala-na-136percent.html
[6] Българска търговско-промишлена палата. Фармацевтичният пазар на Казахстан през 2025 г. (04.03.2026). https://www.infobusiness.bcci.bg/content/file/02.03_.Фармацевтичният_пазар_на_Казахстан_през_2025_.04_.03_.2026_.pdf
[7] GSK Pro. Ways to improve efficiency of your pharmacy (FEFO/FIFO; WHO/JSI Practical Pharmacy for Developing Countries, 2010). https://gskpro.com/en-ng/resources/pharmacy_resources/pharmacyeducation/article1
[8] ҚР ДСМ-112/2020 бұйрығы. Рецепттерді жазу, есепке алу және сақтау қағидалары (Правила выписывания, учета и хранения рецептов).
[9] ҚР Кодексі, 07.07.2020 № 360-VI ҚРЗ. Халық денсаулығы және денсаулық сақтау жүйесі туралы. https://pavlodar.com/zakon/?all=040027&dok=06900
[10] Bizmedia.kz. В каком случае возможно вернуть лекарства в аптеки Казахстана (ҚР ДСМ-104/2020 бұйрығына сілтеме). 20.09.2023. https://bizmedia.kz/2023-09-20-v-kakom-sluchae-vozmozhno-vernut-lekarstva-v-apteki-kazahstana/
[11] Kazpravda.kz. Правила оптовой и розничной реализации лекарств и медизделий изменили в РК (приказ от 08.10.2024). https://kazpravda.kz/n/v-pravila-optovoy-i-roznichnoy-realizatsii-lekarstvennyh-sredstv-vneseny-izmeneniya
[12] ҚР Денсаулық сақтау министрлігі. Надлежащая аптечная практика (GPP) стандарты. https://www.gov.kz/uploads/2023/2/28/82bd7fba541b29b9477aa542cc39311c_original.25379.docx
[13] Department of Health Abu Dhabi. Medication storage and inventory standard (near expiry medicines — 3 months). https://www.doh.gov.ae/-/media/A48AF139A647407FA5BAE018A1D81E46.ashx
[14] AIIMS Raipur. SOP on near expiry and expiry drugs. https://www.aiimsraipur.edu.in/upload/official/65094fd615137_SOP%20NEAR.pdf