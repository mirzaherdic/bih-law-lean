#!/usr/bin/env python3
"""Norms of Prilog 2-14 of the RS rulebook on the qualifications of teachers in secondary technical and vocational
schools (29/12, 80/14, 83/15), MH-3013.

    python3 scripts/corpus/rs_teacher_qualifications_norms.py [--check | --rows]

The annexes are tables ЗАНИМАЊЕ / ПРЕДМЕТ / ВРСТА СТРУЧНЕ СПРЕМЕ kept as lines in reading order: a line can end one
cell and start the next, and the occupation (set in the middle of its tall cell) stands between two of its subjects.
The script reads them back into rows (occupation, subject, part of the subject) and writes one norm per row. An
occupation ends with its practical training; where it has none, STARTS names the paragraph the next one starts at. It
stops when an occupation's printed name is not among its own rows, a subject comes twice in an occupation, a row has no
qualification, or a subject has no English name here (LEFT_OUT lists the paragraphs that give no row, and why).
Norms of the articles and the norm `#prilog-5` (MH-580, cited by BIH-0320) stay as they are. --rows prints the rows.
"""
from __future__ import annotations

import argparse
import json
import re
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
SLUG = ("pravilnik-o-vrsti-strucne-spreme-nastavnika-i-strucnih-saradnika-u-srednjim-tehnickim-i-srednjim-"
        "strucnim-skolama")
ACT = ROOT / "corpus" / "rs" / SLUG
PRACTICAL = "Практична настава"
CAP, LOW = "А-ЯЂЈЉЊЋЏ", "а-яђјљњћџ"
LABEL = re.compile(rf"^(?:\d+\. ?)?[{CAP} ,\-–]*$")

# annex: (paragraph, subject) of the first subject of an occupation that does not follow the practical training of the
# one before it
ELEMENTS, ANATOMY = "Машински елементи", "Анатомија и физиологија"
STARTS = {7: [(57, ELEMENTS), (119, ELEMENTS), (163, "Технологија образовног профила")],
          12: [(32, "Рачуноводство"), (71, "Банкарска обука"), (104, "Менаџмент")],
          13: [(74, "Анатомија"), (156, "Анатомија"), (225, ANATOMY), (303, ANATOMY), (385, ANATOMY)]}
# paragraphs that give no row: another body's notice on the same gazette page; a heading printed twice
LEFT_OUT = {14: range(12, 19), 5: [125]}

OCCUPATIONS = {
    2: ["food technician (prehrambeni tehničar)", "agricultural technician (poljoprivredni tehničar)",
        "veterinary technician (veterinarski tehničar)", "florist and gardener (cvjećar - vrtlar)",
        "fruit and vine grower (voćar - vinogradar)", "farmer (farmer)", "food processor (prehrambeni prerađivač)",
        "butcher (mesar)", "milk processor (prerađivač mlijeka)", "baker (pekar)"],
    3: ["wood-processing technician (tehničar za obradu drveta)", "forestry technician (šumarski tehničar)",
        "joiner (stolar)", "forester (šumar)", "nursery grower (rasadničar)",
        "maker of primary wood products (proizvođač primarnih proizvoda od drveta)",
        "upholsterer and decorator (tapetar - dekorater)"],
    4: ["mining technician (rudarski tehničar)", "geological technician (geološki tehničar)",
        "metallurgical technician (metalurški tehničar)", "miner (rudar)",
        "operator of mining machinery (rukovalac rudarskom mehanizacijom)", "rolling-mill operator (valjaoničar)",
        "mining-machinery mechanic (mehaničar rudarskih mašina)", "metallurgist (metalurg)",
        "mineral dresser (oplemenjivač mineralnih sirovina)", "geological driller (geobušač)"],
    5: ["mechanical technician (mašinski tehničar)",
        "car mechanic, locksmith, welder, plumber, sheet-metal worker, blacksmith, mechanic, metal grinder, fitter, "
        "metal cutter and precision mechanic (automehaničar, bravar, varilac, instalater, limar, kovač, mehaničar, "
        "metalobrusač, monter, obrađivač metala rezanjem, precizni mehaničar)"],
    6: ["electric power technician (tehničar elektroenergetike)", "electronics technician (tehničar elektronike)",
        "telecommunications technician (tehničar telekomunikacija)", "mechatronics technician (tehničar za mehatroniku)",
        "computer technician (tehničar računarstva)", "car electrician (autoelektričar)", "electrician (električar)",
        "electronics mechanic (elektroničar mehaničar)",
        "telecommunications electronics worker (elektroničar telekomunikacija)"],
    7: ["chemical technician (hemijski tehničar)", "technician in the non-metals industry (tehničar u industriji i "
        "nemetala, as printed)", "pyrotechnician (pirotehničar)", "graphic technician (grafički tehničar)",
        "chemical operator (hemijski operater)"],
    8: ["textile technician (tekstilni tehničar)", "leather technician (kožarski tehničar)", "shoemaker (obućar)",
        "leather worker (kožar)", "tailor (krojač)", "textile worker (tekstilac)",
        "leather-goods maker (galanterista)"],
    9: ["construction technician (građevinski tehničar)", "geodetic technician (geodetski tehničar)",
        "mason, insulation and asphalt worker, steel fixer and concrete worker, carpenter and floor and wall tiler, "
        "stonecutter (zidar, izolater - asfalter, armirač - betonirac, tesar - polagač obloga, kamenorezac)"],
    10: ["road transport technician (tehničar drumskog saobraćaja)", "aviation technician (vazduhoplovni tehničar)",
         "post and telecommunications technician (tehničar PTT saobraćaja)",
         "railway transport technician (tehničar željezničkog saobraćaja)",
         "water transport technician (tehničar vodenog saobraćaja)", "postal clerk (PTT manipulant)",
         "motor vehicle driver (vozač motornih vozila)",
         "operator of construction and loading machinery (rukovalac građevinskih i pretovarnih mašina)",
         "railway transport organiser (organizator željezničkog saobraćaja)", "boatmaster (brodovođa)"],
    11: ["catering and culinary technician (ugostiteljsko-kulinarski tehničar)",
         "tourism technician (turistički tehničar)", "waiter (konobar)", "cook (kuvar)", "confectioner (poslastičar)"],
    12: ["business and legal technician (poslovno-pravni tehničar)", "economic technician (ekonomski tehničar)",
         "banking technician (bankarski tehničar)", "trade technician (trgovački tehničar)",
         "business secretary (poslovni sekretar)", "shop assistant (trgovac)"],
    13: ["medical technician (medicinski tehničar)",
         "obstetric and gynaecological technician (akušersko-ginekološki tehničar)",
         "physiotherapy technician (fizioterapeutski tehničar)", "pharmaceutical technician (farmaceutski tehničar)",
         "dental technician (zubno-stomatološki tehničar)",
         "laboratory and sanitary technician (laboratorijsko-sanitarni tehničar)"],
    14: ["cosmetic technician (kozmetički tehničar)", "hairdresser (frizer)", "photographer (fotograf)"],
}

SUBJECTS = dict(line.split("|") for line in """
Хигијена и контрола|hygiene and control
Познавање сировина|knowledge of raw materials
Машине и уређаји|machines and devices
Микробиологија|microbiology
Технолошке операције|technological operations
Биохемија|biochemistry
Прехрамбена технологија|food technology
Технологија готове хране|technology of prepared food
Анализа и контрола квалитета намирница|analysis and quality control of foodstuffs
Биотехнологија|biotechnology
Основе предузетништва|basics of entrepreneurship
Практична настава|practical training
Биљна производња|plant production
Пољопривредна механизација|agricultural machinery
Анатомија са физиологијом|anatomy with physiology
Еколошка пољопривреда|organic farming
Сточарство са исхраном|livestock farming with nutrition
Ратарство са повртлартсвом|arable farming with vegetable growing
Заштита биља|plant protection
Воћарство са виноградарством|fruit growing with viticulture
Анатомија и физиологија|anatomy and physiology
Фармакологија|pharmacology
Патологија|pathology
Заразне болести|infectious diseases
Паразитске болести|parasitic diseases
Породиљство|obstetrics (veterinary)
Хирургија|surgery
Унутрашње болести|internal diseases
Хигијена намирница животињског поријекла|hygiene of foodstuffs of animal origin
Вртларство|gardening
Цвјећарство|floriculture
Воћарство|fruit growing
Виноградарство са винарством|viticulture with winemaking
Сточарство|livestock farming
Технологија меса|meat technology
Конструисање|engineering design
Технологија материјала|materials technology
Примјена рачунара|use of computers
Обрада дрвета|wood processing
Обликовање намјештаја|furniture design
Припрема производње|preparation of production
Хидротермичка обрада дрвета|hydrothermal wood treatment
Фурнири и фурнирске плоче|veneers and plywood
Аутоматизација производње|automation of production
Иверице и влакнатице|particle boards and fibreboards
Заштита дрвета|wood protection
Педологија са геологијом|soil science with geology
Техничко цртање|technical drawing
Шумска ботаника|forest botany
Метеорологија с климатологијом|meteorology with climatology
Својства и грешке дрвета|properties and defects of wood
Дендрологија с фитоценологијом|dendrology with phytocoenology
Исхрана биљака|plant nutrition
Расадничарство|nursery growing
Машине и алати|machines and tools
Геодезија|geodesy
Ловство|hunting
Уређивање шума|forest management
Искориштавање шума|forest exploitation
Дендрометрија|dendrometry
Заштита биљака|protection of plants
Основе цвјећарске производње|basics of flower production
Дизајн производа|product design
Технологија обраде дрвета|wood-processing technology
Дендрологија са фитоценологијом|dendrology with phytocoenology
Уређивање и искоришћавање шума|management and exploitation of forests
Мјерења у шумарству|measurements in forestry
Заштита шума|forest protection
Метеорологија са климатологијом|meteorology with climatology
Декоративна дендрологија|ornamental dendrology
Технологија цвјећарске производње|technology of flower production
Примарна обрада дрвета|primary wood processing
Технологија тапетарске производње|upholstery technology
Унутрашње декорације|interior decoration
Геологија|geology
Минералогија и петрографија|mineralogy and petrography
Машине и уређаји у рударству|machines and devices in mining
Рударски радови|mining works
Дубинско бушење|deep drilling
Транспорт и извоз|haulage and hoisting
Методе откопавања|excavation methods
Лежишта минералних сировина|mineral deposits
Пројектовање у рударству|design in mining
Геодезија и рударска мјерења|geodesy and mine surveying
Припрема минералних сировина|mineral processing
Општа геологија и хидрогеологија|general geology and hydrogeology
Минералогија и петрологија|mineralogy and petrology
Геолошко картирање|geological mapping
Примјена рачунара у геологији|use of computers in geology
Истраживање лежишта минералних сировина|exploration of mineral deposits
Инжењерска геологија|engineering geology
Заштита животне и радне средине|protection of the living and working environment
Металургија|metallurgy
Машине и уређаји у металургији|machines and devices in metallurgy
Термодинамика|thermodynamics
Добијање метала|extraction of metals
Металуршке пећи|metallurgical furnaces
Мјерни инструменти и аутоматика|measuring instruments and automation
Обрада метала|metal processing
Технологија ливења|casting technology
Испитивање метала|testing of metals
Методе бушења и минирања|drilling and blasting methods
Добијање и прерада метала|extraction and processing of metals
Технологија занимања|technology of the occupation
Механика|mechanics
Основи електротехнике|basics of electrical engineering
Машине и уређаји у припреми минералних сировина|machines and devices in mineral processing
Истражно бушење|exploratory drilling
Истражни радови|exploratory works
Основе машинства и електротехнике|basics of mechanical and electrical engineering
Рачунари и програмирање|computers and programming
Технологија обраде|machining technology
Мотори и моторна возила|engines and motor vehicles
Мјерна техника|measuring technology
Енергетика|power engineering
Хидраулика и пнеуматика|hydraulics and pneumatics
Техничка физика|technical physics
Основе електротехнике|basics of electrical engineering
Екологија и заштита животне средине|ecology and environmental protection
Електротехнички материјали|electrotechnical materials
Електричне инсталације и освјетљење|electrical installations and lighting
Електрична мјерења|electrical measurements
Електроника|electronics
Електричне машине|electrical machines
Електроенергетски системи|electric power systems
Индустријска електроника|industrial electronics
Електромоторни погони|electric motor drives
Електроенергетика|electric power engineering
Примопредајници|transceivers
Дигитална техника|digital technology
Аутоматика|automation
Примјена рачунара са програмирањем|use of computers with programming
Основе телекомуникација|basics of telecommunications
Системи преноса|transmission systems
Телекомуникациона мјерења|telecommunications measurements
Телекомуникационе мреже|telecommunications networks
Рачунарске мреже|computer networks
Финомеханички елементи и конструкције|fine-mechanical elements and structures
Техничка механика|technical mechanics
Технолошке обраде и процеси|technological treatments and processes
Микрорачунари|microcomputers
Програмирање|programming
Електричне машине и погони|electrical machines and drives
Рачунарско вођење процеса|computer process control
Практична настава/лабораторијски рад|practical training / laboratory work
Програмирање и програмски језици|programming and programming languages
Рачунарске компоненте|computer components
Базе података|databases
Електричне инсталације на моторним возилима|electrical installations on motor vehicles
Електричне машине и уређаји|electrical machines and devices
Електроника на моторним возилима|electronics on motor vehicles
Електронски уређаји и склопови|electronic devices and assemblies
Електронски склопови|electronic assemblies
Комуникациона и примопредајна техника|communication and transceiver technology
Телекомуникациони системи и уређаји|telecommunications systems and devices
Органска хемија|organic chemistry
Аналитичка хемија|analytical chemistry
Машине и операције|machines and operations
Неорганска технологија|inorganic technology
Физичка хемија|physical chemistry
Инструментална анализа|instrumental analysis
Органска технологија|organic technology
Аутоматска контрола процеса|automatic process control
Машински елементи|machine elements
Познавање материјала|knowledge of materials
Технологија неметала|technology of non-metals
Технологија образовног профила|technology of the educational profile
Технологија графичког материјала|technology of graphic materials
Графичко обликовање и писмо|graphic design and lettering
Графичке технике|graphic techniques
Дизајн графичких медија|design of graphic media
Примјена рачунара у струци|use of computers in the occupation
Обликовање графичких производа|design of graphic products
Текстилна влакна|textile fibres
Технологија текстила|textile technology
Цртање и сликање|drawing and painting
Технологија одјеће|clothing technology
Конструкција и моделовање одјеће|construction and modelling of clothing
Естетско обликовање|aesthetic design
Основе машинства и аутоматике|basics of mechanical engineering and automation
Испитивање текстила|textile testing
Технологија коже и крзна|leather and fur technology
Конструкција и моделовање производа|construction and modelling of products
Технологија галантерије|technology of leather goods
Технологија обуће|footwear technology
Испитивање материјала|testing of materials
Технологија конфекције коже и крзна|technology of leather and fur garments
Конструкција и моделовање обуће|construction and modelling of footwear
Конструкција и моделовање галантерије|construction and modelling of leather goods
Познавање архитектуре|knowledge of architecture
Цртање са нацртном геометријом|drawing with descriptive geometry
Грађевинске конструкције|building structures
Грађевинска статика и отпорност материјала|structural statics and strength of materials
Нискоградња са хидроградњом|civil engineering works with hydraulic engineering
Пројектовање зграда|design of buildings
Организација грађења|organisation of construction
Бетон|concrete
Примијењена геодезија|applied geodesy
Геодетски планови|geodetic plans
Катастар земљишта и аграрне операције|land cadastre and agrarian operations
Фотограметрија|photogrammetry
Основе грађевинарства|basics of construction
Цртање и планови|drawing and plans
Основе саобраћаја и транспорта|basics of traffic and transport
Терет и интегрални транспорт|cargo and integrated transport
Безбједност и регулисање саобраћаја|traffic safety and regulation
Механизација претовара|mechanisation of loading
Саобраћајна инфраструктура|transport infrastructure
Организација превоза|organisation of transport
Саобраћајна психологија|traffic psychology
Енглески језик|English language
Превоз путника и робе|carriage of passengers and goods
Ваздухопловно превозна средства|aircraft
Аутоматска обрада података|automatic data processing
Ваздухопловна пристаништа|airports
Контрола летења|air traffic control
Ваздухопловна навигација|air navigation
Поштански саобраћај|postal traffic
Саобраћајни системи и ПТТ географија|transport systems and postal and telecommunications geography
Економика ПТТ саобраћаја|economics of post and telecommunications
Телеграфски саобраћај|telegraph traffic
Телефонски саобраћај|telephone traffic
Новчано пословање|money operations
Аутоматизација и механизација у ПТТ саобраћају|automation and mechanisation in post and telecommunications
Основи саобраћаја и транспорта|basics of traffic and transport
Жељезничка постројења|railway installations
Организација жељезничког саобраћаја|organisation of railway traffic
Кочнице и кочење жељ. возила|brakes and braking of railway vehicles
Употреба кола и локомотива|use of wagons and locomotives
Дизел и електричне локомотиве|diesel and electric locomotives
Служба вуче|traction service
Техничка колска служба|technical wagon service
Транспортно рачуноводство|transport accounting
Метеорологија|meteorology
Основе пловидбеног права|basics of navigation law
Ријечна и поморска навигација|river and sea navigation
Хидроградња са хидрометријом|hydraulic engineering with hydrometry
Бродска медицина|ship medicine
Теорија брода, стабилитет и крцање|ship theory, stability and loading
Пловидбена превозна средства|vessels
Регулисање водотока|regulation of watercourses
Бродски уређаји|ship's equipment
Експлоатација бродова и лука|operation of ships and ports
Пловидбени прописи|navigation regulations
ПТТ техника|post and telecommunications technology
Економика транспорта|transport economics
Електротехника и електроника|electrical engineering and electronics
Складишта|warehouses
Безбједност саобраћаја|traffic safety
Превоз робе|carriage of goods
Грађевинске и претоварне машине|construction and loading machinery
Основе туризма и угоститељства|basics of tourism and catering
Услуживање|serving
Куварство|cookery
Познавање робе|knowledge of goods
Хигијена|hygiene
Привредна математика|business mathematics
Умјетничко обликовање|artistic design
Хотелијерство|hotel management
Агенцијско и хотелијерско пословање|travel agency and hotel operations
Пословна информатика|business informatics
Историја умјетности|history of art
Финансијско пословање|financial operations
Статистика|statistics
Економика туризма|tourism economics
Маркетинг у туризму|marketing in tourism
Основи туризма и угоститељства|basics of tourism and catering
Посластичарство|confectionery
Пекарство|baking
Право|law
Економија|economics
Књиговодство|bookkeeping
Монетарна економија и банкарство|monetary economics and banking
Рачуноводство|accounting
Пословна комуникација|business communication
Банкарска обука|banking training
Банкарско пословање|banking operations
Канцеларијско пословање|office work
Информатика|informatics
Банкарске процедуре|banking procedures
Банкарско право|banking law
Финансијска математика|financial mathematics
Менаџмент|management
Економика трговине|trade economics
Трговинско пословање|trade operations
Трговачка математика|commercial mathematics
Анатомија|anatomy
Здравствена њега|nursing care
Физиологија|physiology
Хигијена са здравственим васпитањем|hygiene with health education
Медицинска психологија|medical psychology
Инфектологија|infectious disease medicine
Интерна медицина|internal medicine
Медицинска биохемија|medical biochemistry
Здравствена њега са породичном медицином|nursing care with family medicine
Педијатрија|paediatrics
Гинекологија и акушерство|gynaecology and obstetrics
Неуропсихијатрија|neuropsychiatry
Гинекологија|gynaecology
Акушерство|obstetrics
Здравствена њега и рехабилитација|nursing care and rehabilitation
Основе масаже|basics of massage
Физикална терапија|physical therapy
Кинезиологија|kinesiology
Основе клиничке медицине|basics of clinical medicine
Кинезитерапија|kinesitherapy
Специјална рехабилитација|special rehabilitation
Здравствена заштита са првом помоћи|health care with first aid
Фармацеутска технологија|pharmaceutical technology
Фармакогнозија|pharmacognosy
Ботаника|botany
Фармацеутска хемија|pharmaceutical chemistry
Увод у козметологију|introduction to cosmetology
Санитарна хемија|sanitary chemistry
Морфологија зуба|dental morphology
Технологија зуботехничког материјала|technology of dental-technical materials
Фиксна протетика|fixed prosthetics
Болести зуба|dental diseases
Тотална протеза|complete denture
Пародонтологија и орална медицина|periodontology and oral medicine
Дјечија и превентивна стоматологија|paediatric and preventive dentistry
Парцијална протеза|partial denture
Ортопедија вилица|orthodontics
Орална хирургија|oral surgery
Лабораторијске технике|laboratory techniques
Микробиологија и паразитологија|microbiology and parasitology
Епидемиологија|epidemiology
Токсиколошка хемија|toxicological chemistry
Дезинфекција, дезинсекција и дератизација|disinfection, pest control and rodent control
Општа и комунална хигијена|general and municipal hygiene
Хематологија са трансфузиологијом|haematology with transfusion medicine
Санитарна хемија и техника|sanitary chemistry and technology
Медицина рада са здравственом статистиком|occupational medicine with health statistics
Естетска њега|aesthetic care
Естетскокорективна козметика|aesthetic corrective cosmetics
Козметологија|cosmetology
Физикална медицина|physical medicine
Хигијена и прва помоћ|hygiene and first aid
Дерматологија|dermatology
Естетска хирургија|aesthetic surgery
Индустријска технологија|industrial technology
Естетика струке|aesthetics of the occupation
Технологија фотографије|photography technology
Теорија форме|theory of form
Дигитална фотографија|digital photography
""".strip().splitlines())

FOR_OCCUPATION = {   # 'За занимање …:' inside the practical training of a group of occupations
    "бравар": "locksmith", "варилац": "welder", "инсталатер": "plumber", "лимар": "sheet-metal worker",
    "ковач": "blacksmith", "механичар": "mechanic", "металобрусач": "metal grinder", "монтер": "fitter",
    "обрађивач метала резањем": "metal cutter", "прецизни механичар": "precision mechanic", "зидар": "mason",
    "изолатер-асфалтер": "insulation and asphalt worker", "армирач-бетонирац": "steel fixer and concrete worker",
    "тесар-полагач облога": "carpenter and floor and wall tiler", "каменорезац": "stonecutter"}
GRADES_5 = ("the heading 'У другом и трећем разреду' (second and third grade) is read with the lines for single occupations "
            "printed after it")
# Rows whose cells the reading order takes apart, read by hand: (annex, first and last paragraph) -> rows
# (occupation, subject, conditions, quote)
ECONOMIST = "- дипломирани економиста"
INFORMATICS = ("- дипломирани економиста - смјер пословне информатике; - дипломирани инжењер електротехнике, смјер "
               "рачунарства; - професор електротехнике, смјер рачунарства; - дипломирани инжењер електронике, смјер "
               "рачунарства; - професор информатике")


def modules(occupation: int) -> list[tuple]:
    rows = [("I", "1, 2, 3, 4", ECONOMIST, "I 1, 2, 3, 4 "), ("II", "5, 6, 7, 8", ECONOMIST, "II 5, 6, 7, 8 "),
            ("III", "9, 10", ECONOMIST, "9, 10 "), ("III", "11, 12", INFORMATICS, "11, 12 "),
            ("III", "13, 14, 15, 16", ECONOMIST, "13, 14, 15, 16 "),
            ("IV", "17, 18", "- дипломирани правник", "IV 17, 18 ")]
    return [(occupation, PRACTICAL, [f"grade {g} (razred)", f"modules {m} (moduli)"], lead + q) for g, m, q, lead in rows]


BY_HAND = {
    (12, 17, 32): modules(1),
    (12, 59, 71): modules(2),
    (13, 477, 487): [
        (6, "Санитарна хемија и техника", ["the theory part of the subject (teorija), module I"],
         "а) теорија: I модул - дипломирани фармацеут, специјалиста за санитарну хемију; - дипломирани фармацеут; "
         "- професор хемије; - дипломирани хемичар;"),
        (6, "Санитарна хемија и техника", ["the theory part of the subject (teorija), module II"],
         "теорија: II модул - дипломирани грађевински инжењер; - дипломирани инжењер архитектуре"),
        (6, "Санитарна хемија и техника",
         ["the exercises and practical training of the subject (vježbe i praktična nastava), module II"],
         "б) вјежбе и практична настава - II модул … Санитарна хемија и техника - дипломирани грађевински инжењер; "
         "- дипломирани инжењер архитектуре")],
}
# the words of the first and the last of those paragraphs that belong to the rows around them
OUTSIDE = {(12, 17, 32): ("- дипломирани математичар - информатичар", "Рачуноводство"),
           (12, 59, 71): ("- дипломирани математичар - информатичар", "Банкарска обука")}
LATIN = dict(zip("абвгдђежзијклљмнњопрстћуфхцчџш", "a b v g d đ e ž z i j k l lj m n nj o p r s t ć u f h c č dž š".split()))


def latin(text: str) -> str:
    return "".join(LATIN[c] if c in LATIN else LATIN[c.lower()].capitalize() if c.lower() in LATIN else c for c in text)


def tokens(annex: int, paragraphs: list[str]):
    """(kind, text, paragraph): O occupation name, S subject, P part of a subject, Q qualification, H place of the
    rows of BY_HAND."""
    for i, line in enumerate(paragraphs):
        if i in LEFT_OUT.get(annex, ()):
            continue
        if LABEL.match(line):
            yield "O", line, i
            continue
        hand = next((key for key in BY_HAND if key[0] == annex and key[1] <= i <= key[2]), None)
        if hand:         # the first line may begin, and the last end, with text outside the cells read by hand
            before, after = OUTSIDE.get(hand, ("", ""))
            if i == hand[1]:
                line = before
            elif i == hand[2]:
                yield "H", str(hand[1]), i
                line = after
            else:
                continue
            if line not in paragraphs[i]:
                raise SystemExit(f"Prilog {annex}, paragraph {i}: {line!r} is not in it")
            if not line:
                continue
        if m := re.match(rf"(\d+\. [{CAP}]+) (?=[{CAP}][{LOW}])", line):       # '4. РУДАР Конструисање'
            yield "O", m[1], i
            line = line[m.end():]
        for piece in re.split(rf"(?<=[{LOW};.,V]) (?=[{CAP}][{LOW}]|У (?:првом|другом) )", line):
            number = re.search(r" (\d+\.)$", piece)                             # '- доктор медицине 5.'
            piece = piece[:number.start()] if number else piece
            if piece.startswith("- "):
                yield "Q", piece, i
            elif piece == "У другом и трећем разреду":      # over the lines 'За занимање …:', in their conditions
                continue
            elif re.match(r"[аб]\) ", piece):
                yield "P", piece, i
            elif m := re.match(r"(.*?) (- .*)", piece):
                yield "S", m[1], i
                yield "Q", m[2], i
            else:
                yield "S", piece, i
            if number:
                yield "O", number[1], i


def rows(annex: int, paragraphs: list[str]) -> list[dict]:
    out: list[dict] = []
    occupation, labels, broken = 1, {}, False
    for kind, text, i in tokens(annex, paragraphs):
        if kind == "O":
            broken = True
            if m := re.match(r"(\d+)\.", text):
                labels[int(m[1])] = len(out)
            continue
        if kind == "H":
            for occ, subject, conditions, quote in BY_HAND[annex, int(text), i]:
                listed = re.split(r" (?=- дипломирани |- професор )", " " + quote.split(" … ")[-1])
                out.append({"occupation": occ, "subject": subject, "part": None, "conditions": conditions,
                            "qualifications": [q.removeprefix("- ").rstrip("; ") for q in listed if q.startswith("- ")],
                            "quote": [quote], "paragraph": i})
        elif kind == "S" and not text.startswith(("За ", "У ")):
            if out and (i, text) in STARTS.get(annex, []) or (
                    out and out[-1]["subject"].startswith(PRACTICAL) and "conditions" not in out[-1]):
                occupation += 1
            out.append({"occupation": occupation, "subject": text, "part": None, "quote": [text], "qualifications": [],
                        "paragraph": i})
        elif kind in "SP":                     # a part of the subject: 'а) теорија:', 'За занимање бравар:'
            if out[-1]["qualifications"]:
                out.append(dict(out[-1], qualifications=[], quote=[out[-1]["subject"], "…"]))
            out[-1]["part"] = text
            out[-1]["quote"].append(text)
        else:
            if broken:
                out[-1]["quote"].append("…")
            out[-1]["quote"].append(text)
            out[-1]["qualifications"].append(text.removeprefix("- ").rstrip(";,. "))
        broken = False
    verify(annex, out, labels, occupation)
    return out


def verify(annex: int, out: list[dict], labels: dict, occupations: int) -> None:
    """labels: number of the printed occupation -> how many rows were open when its name came."""
    names = OCCUPATIONS[annex]
    problems = []
    if occupations != len(names) or sorted(labels) != list(range(1, len(names) + 1)):
        problems.append(f"{occupations} occupations read, labels {sorted(labels)}, {len(names)} names")
    for number, k in labels.items():         # the name stands before, or between, the subjects of its occupation
        around = {r["occupation"] for r in out[max(k - 1, 0):k + 1]}
        if number not in around:
            problems.append(f"label {number}. stands inside occupation {around}")
    seen = set()
    for r in out:
        if r["subject"] not in SUBJECTS:
            problems.append(f"no English name: {r['subject']!r} (paragraph {r['paragraph']})")
        key = (r["occupation"], r["subject"], r["part"], str(r.get("conditions")))
        if key in seen:
            problems.append(f"twice: {key}")
        seen.add(key)
        if not r["qualifications"]:
            problems.append(f"no qualification: {key}")
    if problems:
        raise SystemExit(f"Prilog {annex}:\n  " + "\n  ".join(problems))


def part_conditions(annex: int, r: dict) -> list[str]:
    part = r["part"]
    if part is None:
        return []
    if part.startswith("За занимање "):
        name = part.removeprefix("За занимање ").rstrip(":")
        return [f"the occupation is {FOR_OCCUPATION[name]} ({latin(name)})"] + ([GRADES_5] if annex == 5 else [])
    if part == "У првом разреду у свим занимањима":
        return ["the first grade, in all occupations of the row (as the heading before the line says)"]
    if part.startswith("За дио обуке вожње"):
        return ["the part of the training that is driving (obuka vožnje), fifth degree (V stepen)"]
    if part.startswith("За осталу"):
        return ["the practical training other than driving (ostala praktična nastava)"]
    if part.startswith("а) теорија"):
        return ["the theory part of the subject (teorija)"]
    if part.startswith("б) вјежбе и практична настава"):
        return ["the exercises and practical training of the subject (vježbe i praktična nastava)"]
    if part.startswith("б) вјежбе"):
        return ["the exercises of the subject (vježbe)"]
    raise SystemExit(f"part not read: {part!r}")


def norms(annex: int, paragraphs: list[str], first: int) -> list[dict]:
    out = []
    for k, r in enumerate(x for x in rows(annex, paragraphs) if x["part"] != "За занимање ауто-механичар:"):
        practical = r["subject"].startswith(PRACTICAL)
        occupation = OCCUPATIONS[annex][r["occupation"] - 1]
        number = first + k
        conditions = [f"occupation {r['occupation']} of the annex: {occupation}", *r.get("conditions", []),
                      *part_conditions(annex, r)]
        out.append({
            "id": f"rs/{SLUG}#prilog-{annex}" + (f".{number}" if number > 1 else ""), "article": f"Prilog {annex}",
            "modality": "permission",
            "addressee": "teacher of practical training (nastavnik praktične nastave)" if practical
                         else "teacher (nastavnik)",
            "action": f"teach the subject {SUBJECTS[r['subject']]} ({latin(r['subject'])}), if holding "
                      + ("the qualification listed: " if len(r["qualifications"]) == 1 else "one of the qualifications listed: ")
                      + "; ".join(r["qualifications"]),
            "conditions": conditions, "values": {}, "refs": [f"čl. {annex + 4}"],
            "quote": " ".join(r["quote"])})
    return out


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__.split("\n\n")[0])
    parser.add_argument("--check", action="store_true", help="fail if norms.jsonl differs; write nothing")
    parser.add_argument("--rows", action="store_true", help="print the rows; write nothing")
    args = parser.parse_args()
    entries = [json.loads(line) for line in (ACT / "articles.jsonl").read_text(encoding="utf8").splitlines()]
    path = ACT / "norms.jsonl"
    old = [json.loads(line) for line in path.read_text(encoding="utf8").splitlines()]
    new = [n for n in old if not n["article"].startswith("Prilog")]
    for entry in entries:
        if not entry["article"].startswith("Prilog"):
            continue
        annex = int(entry["article"].split()[1])
        if args.rows:
            for r in rows(annex, entry["paragraphs"]):
                print(annex, r["occupation"], r["paragraph"], r["subject"], r["part"] or r.get("conditions") or "",
                      len(r["qualifications"]), sep=" | ")
            continue
        kept = [n for n in old if n["id"].endswith("#prilog-5")] if annex == 5 else []
        new += kept + norms(annex, entry["paragraphs"], 1 + len(kept))
    if args.rows:
        return 0
    text = "".join(json.dumps(n, ensure_ascii=False) + "\n" for n in new)
    if args.check:
        same = text == path.read_text(encoding="utf8")
        print("norms.jsonl is current" if same else "norms.jsonl differs: run the script")
        return 0 if same else 1
    path.write_text(text, encoding="utf8")
    print(f"{len(new)} norms")
    return 0


if __name__ == "__main__":
    sys.exit(main())
