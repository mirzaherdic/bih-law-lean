"""Notes written into meta.json by zzh_internal_affairs.py (MH-215): what each act's text is, where it came from and how
each amending act was read."""

_CHECK_ZUP = (
    "Amendment check (2026-12-21): the Assembly's decision on the appointment of the Nezavisni odbor (session of July "
    "2025, skupstina-zzh.ba/Documents/2025/7022/) cites the law as '12/03, 1/04, 16/08, 14/16 i 15/21'; 15/21 cites it "
    "as '12/03, 1/04, 16/08 i 14/16' and 14/16 as '12/03, 1/04 i 16/08'. The Assembly's yearly reports on its work "
    "(2020–2023, 'Izvješća o radu Skupštine') list one amending law (2021, 15/21) and none in 2020, 2022 or 2023; the "
    "agendas of its sessions of 2024 – December 2026 (the calls 'Poziv na N. sjednicu', 15th to 26th regular session "
    "of the 2022–2026 term and the first three of the new term) name no law on internal affairs. The Ministry's page "
    "lists the same five issues. The gazette's own archive (skupstina-zzh.ba, NarodneNovineApp) needs a login and was "
    "not read.")

_CHECK_ZPS = (
    "Amendment check (2026-12-21): 2/25 cites the law as '8/07, 16/07, 13/08, 17/08, 12/15, 4/18, 21/21, 29/21 i "
    "27/23'; each earlier amending act cites the ones before it. The Assembly's yearly reports (2020–2023) list the "
    "amending laws of 2021 (21/21, 29/21) and 2023 (27/23, adopted at the 10th session of 8. 8. 2023); its session "
    "agendas of 2024 – December 2026 name the bill of 2/25 (20th session, 23. 1. 2025) and, at the 25th and 26th "
    "sessions (April and June 2026), the Zakon o plaćama i naknadama policijskih službenika Županije "
    "Zapadnohercegovačke, adopted at the 26th session on 10. 6. 2026 and published in 14/26, which displaces provisions of "
    "this law on pay (the next note). The gazette's own archive needs a login and was not read.")

# MH-797: a reading of both laws, recorded here and not applied to the text.
_PAY_LAW = (
    "Which provisions the pay law displaces (MH-797; a reading of both laws, not applied to the text or the norms). The Zakon o "
    "plaćama i naknadama policijskih službenika Županije Zapadnohercegovačke (14/26, corpus/canton-zapadnohercegovacki/"
    "zakon-o-placama-i-naknadama-policijskih-sluzbenika-zupanije-zapadnohercegovacke) was read in the Government's bill, but for its first and last pages; the "
    "Assembly adopted three amendments whose words were not found. Its čl. 35 a) (the bill's čl. 36 a) ends, on the day its application begins, 'odredbe "
    "Zakona o policijskim službenicima … koje se odnose na plaće, dodatke i ostale naknade ako su drugačije uređene ovim "
    "Zakonom', naming no article. That day is **1. 6. 2026**, read in the gazette (its čl. 37, 14/26 p. 852; "
    "MH-867); procedures begun before it finish under the old rules (its čl. 36). Displaced from that day, if the pay law's provisions are as in the bill, as regulated differently: čl. 85 st. 1 (the "
    "Government sets the base; pay law čl. 8: the budget execution law or the decision on temporary financing, after negotiations, "
    "with a 'bod'); čl. 85 st. 4 and čl. 95 as to the coefficients (a bylaw; pay law čl. 9: a table in the law); čl. 86 (base x "
    "coefficient, 0,5% for each full year; pay law čl. 6 and 7: base x bod x coefficient, 0,5% for each started year, at least "
    "70% of the average net salary in the Federation); čl. 87 st. 1, 3 and 4 (a supplement of up to 30%, and 10% more the minister 'će odrediti'; "
    "pay law čl. 10: 35%, 45% for the Special Police and crime scene technicians, and 10% more the minister 'može' set); čl. 88 "
    "st. 3 (the police body's notice board; pay law čl. 11 st. 3: the Ministry's); čl. 89 as to sick leave (pay law čl. 14: 42 days, then the "
    "Federation's regulation and the difference); čl. 90 (40% and 30% for overtime; pay law čl. 17: a percentage set by decree or collective "
    "agreement, night work not counted as overtime); čl. 92 (6, 9 or 12 monthly salaries by length of service; pay law čl. 19: 5, or 10 above 15 years of "
    "pensionable service); čl. 93 st. 4 (natural death: some funeral costs and four last net salaries to the supported family; pay law čl. 20 st. "
    "2: three average net salaries in the Federation to a member of the immediate family), with the pay law's own list of the immediate family (čl. 21) "
    "in place of čl. 38 st. 3 for these allowances only; čl. 95 as to the criteria and amounts the pay law now sets itself or leaves "
    "to another act.",
    "The pay law's reach, continued (the same reading). To the extent both regulate the same work or allowance: čl. 99 st. 5 (money or free hours for "
    "work in special conditions, by the minister's bylaw; pay law čl. 17, by decree or collective agreement: the option of free hours is not mentioned there); čl. 94 st. 1 "
    "items a) to e) and g) to i) (a list without amounts; pay law čl. 16, 20 st. 5, 22 to 27 set the amounts or the regulation that does). "
    "Same rule in both, so not displaced: čl. 84 st. 2, čl. 85 st. 2 and 3 (ten ranks, the highest and lowest coefficient), čl. 88 st. 1 and 2, čl. 91 (60 km), čl. 93 st. 1 to 3 "
    "(the other funeral costs are set by 'nadležno tijelo', not the minister). Not regulated by the pay law, so they stay: čl. 84 st. 1, čl. 87 st. "
    "2 (the supplement is tied to the post), čl. 89 as to annual and paid leave, čl. 94 st. 1 item f) (training costs), čl. 96 (payslip), and the rules on pay outside "
    "chapter IX (pay during suspension, čl. 115; disciplinary fines, čl. 112). The boundary cases (čl. 87 st. 2, 94, 99 st. 5) are for a lawyer.",
)

ZUP_NOTES = [
    "No official consolidated text: the base is the law as published (Narodne novine Županije Zapadnohercegovačke "
    "12/03 of 31. 12. 2003, item 190, pp. 252–264; Skupština, 29. 12. 2003, Broj: 01-VIII-210/03), with the "
    "correction 1/04 and the amending laws 16/08, 14/16 and 15/21 applied by scripts/corpus/amend.py from "
    "scripts/corpus/amendments/canton-zapadnohercegovacki-zakon-o-unutarnjim-poslovima.json; every inserted text checked "
    "word for word against the act the edit names (scripts/corpus/zzh_internal_affairs.py).",
    "Source of 12/03: the Ministry of Internal Affairs' copy of the gazette pages posted on its former site in 2015 "
    "(http://mupzzh.ba/wp-content/uploads/2015/05/Zakon-o-unutarnjim-poslovima1.pdf, read from the Wayback Machine, "
    "web.archive.org/web/2020id_/…), 13 pages with a text layer (pages 252–264 of issue 12, the law and parts of the "
    "acts before and after it). Its fonts carry the Croatian letters on Windows-1250 code points read as WinAnsi "
    "('è' č, 'æ' ć, 'ð' đ, 'È' Č, 'Æ' Ć, 'Ð' Đ; translated) and draw both ž and Ž with the code 0x95 ('•'): the case is "
    "set by the word (zzh_internal_affairs.zh_case: Ž in words of capitals and at the start of the noun Županija used "
    "as the canton's name, ž elsewhere; lower case 'drugih županija - kantona' (čl. 1, 86) and 'Ustavu županija' (čl. "
    "86) and the capital of 'Žalba ne odlaže' (čl. 13) as read on the scan). The Ministry's current page "
    "(mupzzh.gov.ba, 'Zakoni i propisi') posts the same 13 pages as a scan without a text layer "
    "('Zakon-o-unutarnjim-poslovima.pdf', Canon iR-ADV 4225, 2022); the scan was used to read the decisions on ž/Ž, "
    "the paragraphs of čl. 29 and the printed slips listed below.",
    "Language: Croatian (the gazette's only edition): 'članak', 'stavak', 'točka', 'Ministarstvo unutarnjih poslova'.",
    "Layout read (scripts/corpus/zzh_gazette.py): article headings 'Članak N.' and chapter titles 'I. OPĆE ODREDBE' in "
    "the body font (taken as titles by their form), sub-titles 'a) Komesar policije' in bold ('section'); paragraphs are "
    "not numbered and start with a first-line indent (each break read from the indent and the short line before it, "
    "listed below; čl. 29 'Nezavisni odbor:' starts a paragraph after a line printed without a full stop, read on the "
    "scan). The law numbers no paragraph and cites them by position ('stavka 1. ovog članka'; 14/16 and 15/21 as "
    "'stavak (2)', 'stavak (3)'): paragraphs_by_position. Lists: indents '-' and items '1)', '1.' as lines of their "
    "paragraph; items '1.' that the page prints inline after a lead-in ending ':' (old čl. 48, 90) as lines too.",
    "Printed slips kept (read on the scan): 'raspoređuje i razrješava službenike Uprave policije na na i sa "
    "odgovarajućih radna radnih mjesta' (čl. 23, item 5); čl. 26 second paragraph lists items 1) to 7) and 9) (no 8)); "
    "the first paragraph of čl. 26 ends 'policijskog komesara' without a full stop; '10)redovito' (čl. 23) written "
    "'10) redovito'; 'Postrojbe za potporu ;' (čl. 23).",
    "1/04 (Ispravka Zakona o unutarnjim poslovima, 9. 2. 2004, item 12, p. 7; the Assembly's secretary, Broj: 01-14/04) "
    "corrects old čl. 41 (adds 'i Zakonu o prekršajima'); transcribed from the Ministry's scan "
    "(scripts/corpus/transcribed/canton-zapadnohercegovacki-ispravka-zakona-o-unutarnjim-poslovima-1-04.txt). Applied, "
    "then deleted with the article by 16/08 čl. 17.",
    "16/08 (Zakon o izmjenama i dopunama, 10. 11. 2008; in force on the day after its publication, its čl. 32) "
    "rewrites the law: it replaces čl. 1, 4, 11, 12, 14, 15, 16, 17, 19 and 20, inserts čl. 12a, 15a, 15b and a "
    "chapter 'II.a UPRAVA POLICIJE' before čl. 14, deletes chapter IV 'KABINET MINISTRA' (čl. 20 then belongs to "
    "chapter III), chapter V with čl. 21–23, chapter VII with čl. 33–52, chapters VIII and IX with čl. 53–61, chapter X "
    "with čl. 62–85 and čl. 89, renumbers chapter VI as IV (čl. 24–32 as čl. 21–29), XI as VI (čl. 86, 87 as 36, 37) and "
    "XII as VII (čl. 88, 90, 91, 92, 93 as 38, 39, 40, 41, 42), and inserts a chapter 'V. UPOSLENICI MINISTARSTVA, "
    "TEMELJNA OBUKA I STRUČNO OSPOSOBLJAVANJE' with new čl. 30–35. Deleted articles are removed (their numbers are "
    "taken by the renumbered and new ones). Read so: '„Rješenje iz stavka 1. … preispitivanja. Stavak 4. briše se“' "
    "(its čl. 6) as the new third paragraph of čl. 13 and the deletion of the fourth; 'stavak 1. točka 3.' of old čl. "
    "92 (its čl. 30) as the third indent of čl. 41, which keeps its dash; the three lines of čl. 39 first paragraph "
    "('Instrukciju …', 'Odluku …', 'Pravilnik …') are printed without labels and kept as lines of the paragraph; the new "
    "articles have no titles (the law's articles have none).",
    "14/16 (Zakon o izmjenama i dopunama, 14. 7. 2016; in force on the day after its publication) replaces čl. 12a "
    "third paragraph, shortens čl. 24 second paragraph after 'komesara', deletes the second indent of item 7) of čl. "
    "26 second paragraph, and replaces čl. 30 third and fourth paragraphs. 15/21 (Zakon o izmjenama i dopunama, "
    "30. 6. 2021; in force on the eighth day after its publication, its čl. 5) replaces čl. 12, čl. 12a third paragraph "
    "(again), čl. 16 and čl. 17, the new paragraphs numbered '(1)', '(2)', '(3)' as printed.",
    "Kept as printed in the amending acts: 'nadležnost ustroj i rukovođenje', 'ustroj rukovođenje i nadležnost' (čl. 1, "
    "16/08), 'pravosudnim i dugim policijskim tijelima' (čl. 15), 'čl. 31).' beside 'članak 15. a),' (čl. 39), "
    "'Bonn-Petersbergu' (čl. 4).",
    _CHECK_ZUP,
    "Ended by a later act: the Zakon o plaćama i naknadama korisnika Proračuna Županije Zapadnohercegovačke (14/26, in "
    "corpus/), čl. 57 st. (1) a): 'Danom primjene ovoga Zakona prestaju važiti: a) odredbe članka 31. Zakona o unutarnjim "
    "poslovima', applied from 1. 6. 2026 (its čl. 60). The text of čl. 31 (the salary supplement of up to 30%) is kept "
    "and its norms carry the condition; čl. 39 still names the decision adopted under it (MH-869).",
]
ZUP_EXTRA = {
    "gazette": "12/03, 1/04 (ispravka), 16/08, 14/16, 15/21",
    "published": {"issue": "12/03", "date": "2003-12-31",
                  "source": "the issue's running head ('STRANICA 252 - BROJ 12 … SRIJEDA, 31. PROSINCA 2003.')"},
    "paragraphs_by_position": True,
}

ZPS_NOTES = [
    "No official consolidated text: the base is the law as published (Narodne novine Županije Zapadnohercegovačke 8/07 "
    "of 29. 6. 2007, item 205, from p. 188; Skupština, 8th session of 26. 6. 2007), with the amending laws 16/07, 13/08, "
    "17/08, 12/15, 4/18, 21/21, 29/21, 27/23 and 2/25 applied by scripts/corpus/amend.py from "
    "scripts/corpus/amendments/canton-zapadnohercegovacki-zakon-o-policijskim-sluzbenicima-zupanije-zapadnohercegovacke"
    ".json; every inserted text checked word for word against the act the edit names "
    "(scripts/corpus/zzh_internal_affairs.py).",
    "Sources: the Ministry of Internal Affairs (mupzzh.gov.ba, 'Zakoni i propisi') posts the gazette pages of 8/07 and "
    "of every amending law but 27/23 with a text layer (Times New Roman, ToUnicode; each file holds the issue's pages "
    "with the act, other acts around it). 27/23 is not posted: its text is the bill the Government established on "
    "19. 7. 2023 (Broj: 01-834-1/23-13) and sent in the shortened procedure, as posted with the materials of the "
    "Assembly's 10th session (skupstina-zzh.ba/Documents/2023/3871/, a scan, transcribed in "
    "scripts/corpus/transcribed/canton-zapadnohercegovacki-prijedlog-zakona-o-izmjenama-i-dopunama-zakona-o-policijskim-"
    "sluzbenicima-27-23.txt); the Assembly's press release of 8. 8. 2023 reports the law adopted unanimously after a "
    "short debate, and 2/25 cites it as 27/23. The minutes of that session (skupstina-zzh.ba/Documents/2023/5880/Zapisnik10.pdf, p. 7, read "
    "on a rendering; MH-867) record 20 votes for and none against and no amendment put or voted on; they describe the changes as the bill has "
    "them (appeals to the police board, 30 days, a term of four years), and say that the technical remarks of the Office for Legislation were accepted and that the "
    "members had the corrected version before them, not whether the posted scan is that version. **The gazette text of 27/23 was not read** (searched again "
    "on 2026-12-22, MH-797 and MH-867: the Ministries' sites, the canton's inspection authority, the Assembly, the Wayback Machine, web search; the "
    "contents list of a commercial database gives the act and the date 8. 8. 2023, not its text): its three provisions (čl. "
    "122 st. 1 tač. c, čl. 124 st. 2 tač. d and e and st. 5, čl. 125 st. 3) are the bill's words.",
    "Language: Croatian (the gazette's only edition).",
    "Layout read (scripts/corpus/zzh_gazette.py): two columns; article headings 'Članak N.' and the article titles under "
    "them bold, division titles 'DIO …' and 'POGLAVLJE …' bold, 'Odjeljak …' titles italic (one bold, 'Odjeljak 1 – "
    "Činovi'); paragraph labels '1)', '2)', … hang in the margin and the content stream draws them after their first "
    "line: each is put back in front of its line. Labels '1)' at the column's edge are paragraphs (as the law prints "
    "them: '1)', not '(1)'; it cites them 'stavka 1.'), labels further in are list items ('1.', 'a)', '-'), and so are "
    "'1)', '2)' after an unnumbered lead-in ending ':' (čl. 86). A dash drawn as two hyphens is read as one '-'. "
    "Paragraphs the amending laws wrote keep their labels as printed ('(1)', '(2)': čl. 47, 51 st. 2, 59 st. 1, 62a, "
    "62b, 70 st. 2, 76, 104a, 135); a paragraph whose new wording an amending law quotes without its number keeps the "
    "article's label ('2)' in čl. 76 by 13/08, '3)' in čl. 77 by 2/25), and the paragraph 13/08 adds to čl. 93 as "
    "'novi stavak 4.' is labelled '4)' (the label is ours).",
    "Printed so: the heading 'Član 6.' (for 'Članak'), 'Članak 85.*' (an asterisk with no note; read as čl. 85); the "
    "section title 'Odjeljak 2 – Imenovanje i razrješenjepolicijskog komesara' (no space in the text layer); čl. 101 "
    "prints its first two paragraphs without labels and then '3)' … '8)', and its second paragraph ends in a table of "
    "two columns ('Godine radnog iskustva | Radni dani', one row per line, cells joined by ' | '), which 21/21 čl. 6 "
    "replaces row by row; čl. 112 third paragraph ends in a table of three columns (points, minimum and maximum "
    "measure) printed across pp. 19–20, written so too; 'za promicanju u čin' (čl. 76, 13/08); 'po prestaku mandata' and no closing parenthesis in "
    "the title of čl. 62b, 'rukoditelja' (čl. 62b, 4/18); 'ocjenjen' (čl. 75, 4/18); čl. 59 st. 1 ended 'u tom činu..' "
    "before 12/15 replaced it.",
    "Amendments read where their words leave a choice: 16/07 čl. 1 deletes item h) of čl. 46 (item g) keeps its "
    "semicolon); 16/07 čl. 2 replaces čl. 135 with six numbered paragraphs and an unnumbered one with two indents "
    "('Navedena činjenica iznosi se:'); 17/08 čl. 2 inserts čl. 126a under the amending article's title 'Imenovanje "
    "policijskog komesara', which is not given to čl. 126a (the amending acts title their own articles; 'Stupanje na "
    "snagu' in its čl. 3); 4/18 čl. 2 prints the titles of čl. 62a and 62b in parentheses, kept; 4/18 čl. 5 inserts "
    "'POGLAVLJE Xa UMIROVLJENJE POLICIJSKIH SLUŽBENIKA' with čl. 104a and 104b after chapter X; 4/18 čl. 7 (a "
    "transitional rule on officers already in office elsewhere) and 21/21 čl. 7 (a deadline for the Ministry's "
    "rulebook) stay in the amending acts; 21/21 čl. 1 adds after 'naprave' 'a comma and the words „, električni uređaji "
    "za privremeno onesposobljavanje,“' where the text already has a comma after 'naprave': one comma each side "
    "('naprave, električni uređaji za privremeno onesposobljavanje, mogu'); 21/21 čl. 4 deletes the second 'i' of "
    "'rukovođenje i i mjerodavnost' in čl. 60 and adds 'utvrđuje se postupak i mjerodavno tijelo' after 'tijela'; 21/21 "
    "čl. 5 inserts čl. 76 st. (2) and renumbers st. (2) to (4) as (3) to (5) (labels changed), then changes '2' to '3' "
    "in the new st. (5); 21/21 čl. 6 sets the leave days of the table in čl. 101 st. 2; 29/21 replaces the comma after "
    "'studiranja' in čl. 59 st. 1 by 'i' and deletes 'i najmanje tri godine rada u tom činu'; 27/23 čl. 1 gives čl. 122 "
    "st. 1 tač. c) a full stop where tač. d) to h) end with semicolons (as quoted; a space before a comma in the bill "
    "dropped); 2/25 čl. 1 replaces the full stop of čl. 77 st. 2 by a comma and adds the words quoted.",
    "Dates (mastheads): 8/07 29. 6. 2007; 16/07 3. 12. 2007; 13/08 12. 9. 2008; 17/08 10. 12. 2008; 12/15 22. 5. 2015; "
    "4/18 19. 3. 2018; 21/21 10. 9. 2021; 29/21 13. 12. 2021; 2/25 23. 1. 2025. Entry into force: 8/07 čl. 139; 16/07 "
    "on the eighth day after its publication; 13/08 and 17/08 on the day after; 12/15, 4/18, 21/21, 29/21, 27/23 and "
    "2/25 on the eighth day.",
    _CHECK_ZPS,
    *_PAY_LAW,
]
ZPS_EXTRA = {
    "gazette": "8/07, 16/07, 13/08, 17/08, 12/15, 4/18, 21/21, 29/21, 27/23, 2/25",
    "published": {"issue": "8/07", "date": "2007-06-29",
                  "source": "the issue's running head ('STRANICA 188 - BROJ 8 PETAK 29. LIPNJA 2007.')"},
}
