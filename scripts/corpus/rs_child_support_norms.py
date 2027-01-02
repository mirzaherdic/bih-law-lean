#!/usr/bin/env python3
"""Writes norms.jsonl of the RS law on support for the unemployed parent of four or more children and of the four rulebooks under
the RS child protection law (MH-3253).

  python3 scripts/corpus/rs_child_support_norms.py

The norms are written here by hand after reading each article; `rs_employment_norms.Act` copies the quotes from articles.jsonl
(a quote left out is the whole provision, "A|B" its text from the words A to the words B). Run it again after a rebuild.
"""
from rs_employment_norms import Act, CO, DE, OB, PE, PR

LAW = "zakon-o-podrsci-nezaposlenom-roditelju-cetvoro-i-vise-djece-u-republici-srpskoj"
UNDER3 = "pravilnik-o-postupku-utvrdjivanja-potrebe-djeteta-do-tri-godine-zivota-za-pojacanom-njegom"
DISABLED = "pravilnik-o-postupku-utvrdjivanja-potrebe-djeteta-sa-smetnjama-u-razvoju-za-pojacanom-njegom"
RECORDS = "pravilnik-o-vodjenju-evidencija-u-djecjoj-zastiti"
CARER = "pravilnik-o-postupku-utvrdjivanja-potrebe-za-posebnom-njegom-djeteta-koju-pruza-roditelj-njegovatelj"

CHILD = "Zakon o dječjoj zaštiti (rs/zakon-o-djecjoj-zastiti)"
SOCIAL = "Zakon o socijalnoj zaštiti (rs/zakon-o-socijalnoj-zastiti)"
LABOUR = "Zakon o radu (rs/zakon-o-radu)"
FAMILY = "Porodični zakon (rs/porodicni-zakon)"
ZUP = "Zakon o opštem upravnom postupku (rs/zakon-o-opstem-upravnom-postupku)"
CONTRIB = "Zakon o doprinosima (rs/zakon-o-doprinosima)"

THIS, RULE = "this Law", "this Rulebook"
MINISTRY = "Ministry (Ministarstvo porodice, omladine i sporta)"
MINISTER = "Minister (ministar porodice, omladine i sporta)"
GOV = "Government (Vlada Republike Srpske)"
REPUBLIC = "the Republic (budget of the Republic; budžet Republike)"
APPLICANT = "applicant (podnosilac zahtjeva)"
BEN = "beneficiary of the cash benefit (korisnik novčanog primanja)"
BENEFIT = "cash benefit for the parent of four or more children (novčano primanje)"
PARENT = "parent of four or more children (roditelj četvoro i više djece)"
SINGLE = "employed single parent of four or more children (zaposleni samohrani roditelj)"
CENTRE = "centre for social work (centar za socijalni rad / služba socijalne zaštite)"
CSTAFF = "centre for social work (authorised workers; ovlašćeni radnici Centra)"
FUND = "Fund (Public Child Protection Fund; Javni fond za dječju zaštitu)"
PAED = "paediatrician (specijalista pedijatar)"
INST = "authorised health institution (ovlašćena zdravstvena ustanova)"
EMPPARENT = "employed parent, adoptive parent or person entrusted with the child (roditelj)"
FIRST = "first-instance expert commission (prvostepena stručna komisija)"
SECOND = "second-instance expert commission (drugostepena stručna komisija)"
COORD1 = "coordinator of the first-instance expert commission (koordinator prvostepene stručne komisije)"
COORD2 = "coordinator of the second-instance expert commission (koordinator drugostepene stručne komisije)"
SECONDBODY = "second-instance authority (nadležni drugostepeni organ)"
RECORD = "record of beneficiaries of child protection (evidencija korisnika prava i usluga)"

PASSIVE = "passive: the text names no body"
MOVED = ("the text names the centre as the first-instance body; since 107/19 the law gives first-instance decisions to the organisational "
         "units of the Fund (čl. 38), and the centres act only until the Fund's organisation is aligned (čl. 59a st. 3)")
MOVEDREF = [CHILD + " čl. 38", CHILD + " čl. 59a st. 3"]


def support(n):
    a = n.add
    a("1", DE, THIS, "governs a special form of support for the unemployed parent of four or more children (a cash benefit with the contributions on it), the conditions, the amount, the procedure, the records, supervision and other matters of the right")
    a("2-1", DE, THIS, "aims at support by the Republic for parents with four or more children, to improve the material position of their families")
    a("2-2", DE, "aim of čl. 2 st. 1", "is realised by recognising the right to the cash benefit and the contributions on it to the unemployed parent of four or more children", refs="čl. 2 st. 1")
    a("3", DE, "gendered expressions in this Law", "cover both sexes")
    a("4-1", PE, PARENT, "have the right to the cash benefit and the contributions on it", ["only one of the parents", "under the conditions of this Law"], {"count_children_min": 4, "beneficiaries_count_max": 1}, "čl. 6 st. 1")
    a("4-2", PE, SINGLE, "have the right to the cash benefit", ["by way of exception from st. 1", "the text names here only the cash benefit, not the contributions"], {"count_children_min": 4}, ["čl. 4 st. 1", "čl. 6 st. 2"])
    a("4-3", DE, "single parent (samohrani roditelj)", "is a parent defined as such by the law governing family relations", refs=FAMILY)
    a("5-1", OB, APPLICANT, "start the procedure by filing a request with the Ministry", "to have the right to the cash benefit recognised")
    a("5-2", OB, MINISTRY, "conduct the procedure by the law governing administrative procedure", ["unless this Law provides otherwise", PASSIVE], refs=ZUP)
    a("5-3", DE, "administrative fee (administrativna taksa)", "is not paid in the procedure for realising the right under this Law")
    a("6-1", PE, PARENT, "obtain the cash benefit", [
        "(tač. 1) is an unemployed person and has no receipts on another ground above the lowest pay in the Republic",
        "(tač. 2) has four or more children, the youngest of whom is under 18 (the text: 'u dobi do 18 godina života') or is a child over whom parental right is extended by law",
        "(tač. 3) the minor children live with the parent in a common household and are in regular primary schooling, where they meet the conditions for it; as printed after 1/26: 'u Republici Srpskoj ili Brčko Distriktu BiH u Republici Srpskoj'",
        "(tač. 4) has the citizenship of Bosnia and Herzegovina and of Republika Srpska",
        "(tač. 5) has registered permanent residence in Republika Srpska, or in the Brčko District with the entity citizenship of Republika Srpska, for at least three years before the request",
        "(tač. 6) is not finally convicted of criminal offences committed to the detriment of a child or of members of the family or family community"],
      {"count_children_min": 4, "child_age_max": 18, "residence_years_min": 3}, "čl. 4")
    a("6-2", PE, SINGLE, "obtain the cash benefit", "meets the conditions of st. 1 tač. 2 to 6 (not tač. 1, unemployment and the limit on other receipts)", {"count_children_min": 4}, ["čl. 4 st. 2", "čl. 6 st. 1"])
    a("6-3", PE, "guardian with whom four or more children live (staratelj)", "be recognised the right to the cash benefit", [
        "in particularly justified cases",
        "four or more children live with the guardian in a common household",
        "(tač. 1) is an unemployed person and has no receipts on another ground above the lowest pay in the Republic",
        "(tač. 2) has the citizenship of Bosnia and Herzegovina and of Republika Srpska",
        "(tač. 3) has registered permanent residence in Republika Srpska, or in the Brčko District with the entity citizenship of Republika Srpska, for at least three years before the request",
        "the text sets no age or schooling of the children and no bar for a conviction here"],
      {"count_children_min": 4, "residence_years_min": 3})
    a("7-1", OB, APPLICANT, "attach to the request documents, in the original or a certified photocopy, that prove the conditions of čl. 6", "the documents of the nine items that follow", refs="čl. 6", quote="(1) Уз захтјев|подразумијева:")
    old7 = "1/26 added new items 7 and 8 after item 6 and left the old item 7 in place, so two items are numbered 7"
    for action, cond, refs, quote in [
        ("attach proof that the person is not registered in the Single System of Registration, Control and Collection of Contributions on the ground of employment and has no monthly income on another ground above the lowest pay in the Republic, issued by the Tax Administration (item 1)", ["not for the person of čl. 6 st. 2", "the Ministry obtains this document ex officio (st. 4)"], ["čl. 6 st. 2", "čl. 7 st. 4"], "1) доказ да лице није регистровано|члана 6. став 2. овог закона,"),
        ("attach birth register extracts for each child, or the court decision extending parental right over a child over 18, and the death register extract for a deceased parent of the children (item 2)", [], [], "2) изводе|родитеља дјеце,"),
        ("attach the decision of the competent body entrusting the child for protection, care and upbringing (item 3)", "where such a decision was made", [], "3) одлуку|донесена,"),
        ("attach a certificate of citizenship of Bosnia and Herzegovina and of Republika Srpska for the applicant (item 4)", [], [], "4) увјерење|захтјева,"),
        ("attach a certificate of permanent residence for the applicant (item 5)", [], [], "5) потврду|захтјева,"),
        ("attach a certificate of permanent residence for the minor child (item 6)", [], [], "6) потврду|дијете,"),
        ("attach a certificate that the minor child regularly attends primary school in Republika Srpska or the Brčko District (first item 7, new in 1/26)", old7, [], "7) потврду|Брчко Дистрикту БиХ,"),
        ("attach proof that the person is not finally convicted of criminal offences committed to the detriment of a child or of a member of the family or family community (item 8)", [], [], "8) доказ|заједнице,"),
        ("attach a certificate that the minor child regularly attends primary school in Republika Srpska under the Law on Primary Education (second item 7, the old one, printed last)", [old7, "names no school in the Brčko District"], "Zakon o osnovnom vaspitanju i obrazovanju", "7) потврду да малољетно дијете редовно похађа основну школу у Републици Српској у складу|образовању.")]:
        a("7-1", OB, APPLICANT, action, cond, refs=refs, quote=quote)
    a("7-2", OB, APPLICANT, "attach a certified copy of the applicant's identity card and a signed consent to the use of personal data", "beside the documents of st. 1", refs="čl. 7 st. 1")
    a("7-3", PE, MINISTRY, "obtain ex officio other additional documents, working with other institutions and organisations that exercise public powers", "needed for the procedure for recognising the right")
    a("7-4", OB, MINISTRY, "obtain ex officio the document of st. 1 tač. 1 (no registered employment, no income above the lowest pay)", refs="čl. 7 st. 1")
    a("7-5", OB, BEN, "submit every year, from 1 to 31 October, the proofs of st. 1 tač. 5, 6 and 7 (residence of the applicant and the child, regular primary schooling)", ["as printed: 'ovog zakona' (of this Law) where the items are those of st. 1 of this article", "two items of st. 1 are numbered 7; both concern primary schooling", PASSIVE], {"period_from": "10-01", "period_to": "10-31", "count_per_year": 1}, ["čl. 7 st. 1", "čl. 11 tač. 11"])
    a("8-1", CO, GOV, "set by decision the monthly amount in which the cash benefit is paid", quote="(1) Новчано примање|утврђује одлуком")
    a("8-1", PR, GOV, "set the monthly amount of the cash benefit below 750 KM", "the decision itself (7/23, 64/26) is not in the corpus", {"amount_min_km": 750}, quote="не може бити нижи од 750 КМ")
    a("8-2", DE, BENEFIT, "is subject to tax and the contributions on it", ["in accordance with the law governing contributions", "not for beneficiaries from the Brčko District (st. 3)"], refs=[CONTRIB, "čl. 8 st. 3"])
    a("8-3", DE, BENEFIT, "is free of tax and of the contribution for health insurance", "for beneficiaries from the Brčko District", refs=["čl. 8 st. 1", "čl. 8 st. 2"])
    a("9", DE, BENEFIT, "the right to payment is recognised for the month in which the request was filed, in the full amount, that is from the day the procedure was started", "the text joins the whole month and the day of the request by 'odnosno'", refs="čl. 5 st. 1")
    a("10-1", CO, MINISTER, "issue the decision (rješenje) recognising the right to the cash benefit", "after the procedure establishing that the conditions are met")
    a("10-2", PR, "party (stranka)", "appeal against the decision of st. 1", refs="čl. 10 st. 1", quote="(2) Против рјешења из става 1. овог члана не може се изјавити жалба")
    a("10-2", PE, "party (stranka)", "bring an administrative dispute before the competent court against the decision of st. 1", refs="čl. 10 st. 1", quote="може покренути управни спор код надлежног суда")
    for i, (action, cond, vals, refs) in enumerate([
        ("when the youngest child turns 18, or when extended parental right over a child over 18 ends", [], {"child_age_max": 18}, "čl. 6 st. 1"),
        ("when the parent who has the right and the minor child cease to live together", [], {}, "čl. 6 st. 1"),
        ("on the death of the beneficiary", [], {}, []),
        ("when an employment relationship is entered into", "the text makes no exception for the employed single parent of čl. 4 st. 2", {}, ["čl. 4 st. 2", "čl. 6 st. 2"]),
        ("when the citizenship of Bosnia and Herzegovina and the citizenship of Republika Srpska end", [], {}, "čl. 6 st. 1"),
        ("when permanent residence is changed to outside the Republic or the territory of the Brčko District", [], {}, "čl. 6 st. 1"),
        ("when parental right is taken away", "in accordance with the law governing family relations", {}, FAMILY),
        ("at the beneficiary's own request", [], {}, []),
        ("if it is established that the child, because of neglect, abuse or inadequate care by the applicant, is a beneficiary of a right of social protection, that is, is placed in a social protection institution or a foster family", [], {}, SOCIAL),
        ("if the person is finally convicted of criminal offences committed to the detriment of a child or of a member of the family or family community", [], {}, "čl. 6 st. 1"),
        ("for failure to submit the periodic yearly proofs of čl. 7 st. 5", [], {}, "čl. 7 st. 5")], 1):
        a(f"11-t{i}", DE, BENEFIT, "the right ends " + action, cond, vals, refs)
    a("12-1", OB, BEN, "report to the Ministry every change in the conditions of this Law that affects the right", values={"deadline_days": 15, "deadline_from": "the day the change arose"})
    a("12-2", OB, MINISTER, "issue a decision (rješenje) that the right to the cash benefit has ended", "on the beneficiary's report or on information obtained officially that the conditions for further payment are not met", refs=["čl. 11", "čl. 12 st. 1"])
    a("12-3", PR, "party (stranka)", "appeal against the decision of st. 2", refs="čl. 12 st. 2", quote="(3) Против рјешења из става 2. овог члана не може се изјавити жалба")
    a("12-3", PE, "party (stranka)", "bring an administrative dispute before the competent court against the decision of st. 2", refs="čl. 12 st. 2", quote="може покренути управни спор код надлежног суда")
    a("13-1", OB, MINISTRY, "keep records of the beneficiaries of the right, the monthly payments set and all changes")
    a("13-2", OB, "any person to whom the record is available by the nature of their work", "secure the record and keep it as an official secret")
    a("13-3", PE, "any person", "use data from the record", ["in accordance with the regulations on secrecy and protection of beneficiaries' data and the law on personal data protection", PASSIVE])
    a("14-1", OB, MINISTER, "issue a decision (rješenje) annulling the right to the cash benefit and setting the duty to return the funds paid without ground", "it is established that the right was realised unlawfully")
    a("14-2", PR, "party (stranka)", "appeal against the decision of st. 1", refs="čl. 14 st. 1", quote="(2) Против рјешења из става 1. овог члана не може се изјавити жалба")
    a("14-2", PE, "party (stranka)", "bring an administrative dispute before the competent court against the decision of st. 1", refs="čl. 14 st. 1", quote="може покренути управни спор код надлежног суда")
    a("14-3", DE, "funds returned as paid without ground", "are paid into the budget of the Republic")
    a("15", OB, REPUBLIC, "secure the funds needed to realise and use the right under this Law")
    a("16-1", CO, MINISTRY, "supervise the implementation of this Law")
    a("16-2", OB, MINISTRY, "review the decisions that established the right to support", "in accordance with this Law", {"count_per_year_min": 1})
    past = "transitional: for beneficiaries of the financial aid under the Government decision of 90/22 and 91/22"
    a("17-1", OB, MINISTRY, "start ex officio the procedure of deciding on the right to the cash benefit", [past, "they filed a request on the Public Call"], {"deadline_days": 30, "deadline_from": "the day this Law enters into force"})
    a("17-2", OB, "beneficiary of the earlier financial aid who has a right of child protection through the Fund", "start the procedure by a request to the Ministry with the documents of čl. 7", [past, "to realise the right under this Law"], refs=["čl. 7", "čl. 17 st. 1"])
    a("18", DE, THIS, "is published in the Službeni glasnik Republike Srpske and enters into force on 1 January 2023", values={"date_from": "2023-01-01"})


def force(n, number):
    n.add(number, DE, RULE, "enters into force on the eighth day after publication in the Službeni glasnik Republike Srpske", values={"days_after_publication": 8})


def documents(n, where, items):
    for i, item in enumerate(items, 1):
        action, cond, vals, refs = item + ([], {}, [])[len(item) - 1:]
        n.add(f"{where}-t{i}", OB, EMPPARENT, "attach to the request " + action, cond, vals, refs)


def under_three(n):
    a = n.add
    stale = "as printed: 'člana 3. stav 2'; the request and its documents are in čl. 4"
    a("1", DE, RULE, "prescribes the procedure by which the authorised doctor of medicine establishes that a child up to three years of age needs increased care", refs=CHILD + " čl. 31")
    a("2", DE, "authorised doctor of medicine (ovlašćeni doktor medicine)", "is the specialist paediatrician with whom the child is registered", refs=["čl. 1", CHILD + " čl. 31"])
    a("3-1", CO, PAED, "assess the need of a child up to three years of age for increased care", "at the request of one of the employed parents, the employed adoptive parent or the person to whom the guardianship authority entrusted the child", {"child_age_max": 3})
    a("3-2", DE, "assessment of the need for increased care", "is made for deciding on the right to work half of full working time under the labour regulations and on the right to child allowance under the child protection regulations", refs=["čl. 3 st. 1", LABOUR + " čl. 110", CHILD])
    a("4-1", OB, EMPPARENT, "file with the paediatrician the request for a finding and opinion on the child's need for increased care and the need for the employed parent to work half of full working time")
    a("4-2", OB, EMPPARENT, "attach to the request the proofs listed (five items)", refs="čl. 4 st. 1", quote="(2) Уз захтјев|доказе:")
    documents(n, "4-2", [
        ("a certificate of employment of the parent who files it", "not older than one year", {"document_age_months_max": 12}),
        ("a certificate of the work status of the other parent", "not older than one year", {"document_age_months_max": 12}),
        ("a certificate that the other parent does not use the right to work half of full working time for the same child",),
        ("the finding and opinion of the Commission for Assessment of Needs and Guidance of Children and Youth with Developmental Difficulties", "where the assessment was made", {}, CHILD + " čl. 31 st. 2"),
        ("medical documents of a health institution of secondary level with a recommendation for increased care",)])
    a("5-1", OB, PAED, "make the assessment", ["after receiving the request and documents", stale], refs=["čl. 3 st. 2", "čl. 4"])
    a("5-2", OB, PAED, "call the parent and the child for a detailed assessment of the child's need for increased care", ["on the basis of the documents attached", "except in the cases of st. 3"], refs="čl. 5 st. 3")
    a("5-3", OB, PAED, "make the assessment on the basis of the medical documents", ["by way of exception: the child's state of health is severe, or the child is in a health institution", PASSIVE], refs="čl. 5 st. 2")
    a("6-1", OB, PAED, "issue a report on the child's need for increased care")
    a("6-2", OB, PAED, "state in the report the assessment whether the employed parent needs to work one half of full working time, and when that parent's use of the right starts and ends", "the text says what the report contains", refs="čl. 6 st. 1")
    a("6-3", DE, "form of the report (obrazac izvještaja)", "is in Prilog 1, which is part of this Rulebook", refs=["čl. 6 st. 1", "Prilog 1"])
    a("7", OB, PAED, "deliver the report to the applicant and to the employer of the parent", [PASSIVE, "the note on the form (Prilog 1) says that the health institution delivers it to the employer"], refs=["čl. 6", "Prilog 1"])
    force(n, "8")


def disabled(n):
    a = n.add
    stale = "as printed: 'člana 3. stav 2'; the request and its documents are in čl. 4"
    a("1", DE, RULE, "prescribes the procedure by which the authorised health institution establishes that a child with developmental difficulties needs increased parental care and attention", refs=CHILD + " čl. 33")
    a("2-1", DE, INST, "is the authorised health institution by the child's permanent residence", refs="čl. 1")
    a("2-2", CO, "specialist paediatrician or specialist in family medicine authorised by the director of the health institution", "issue the finding and opinion on the child's need for increased parental care, on the parent's need to work one half of full working time, and on when the use of this right starts and ends")
    a("3-1", CO, INST, "assess the need of a child with developmental difficulties for increased parental care and attention", "at the request of one of the parents, the adoptive parent or the person to whom the guardianship authority entrusted the child")
    a("3-2", DE, "assessment of the need for increased parental care", "is made for deciding on the right to work half of full working time under the labour regulations", refs=["čl. 3 st. 1", LABOUR + " čl. 111"])
    a("4-1", OB, EMPPARENT, "file with the health institution the request for a finding and opinion on the child's need for increased parental care and the need for the employed parent to work half of full working time", refs="čl. 2 st. 1")
    a("4-2", DE, "form of the request (obrazac zahtjeva)", "is in Prilog 1, which is part of this Rulebook", refs=["čl. 4 st. 1", "Prilog 1"])
    a("4-3", OB, EMPPARENT, "attach to the request the documents listed (seven items)", refs="čl. 4 st. 2", quote="(3) Уз захтјев|прилаже:")
    documents(n, "4-3", [
        ("proof of the parent's employment", "not older than one year", {"document_age_months_max": 12}),
        ("proof of the work status of the other parent", "not older than one year", {"document_age_months_max": 12}),
        ("proof that the other parent does not use this right for the same child", "the other parent is employed"),
        ("the finding and opinion of the Commission for Assessment of Needs and Guidance of Children and Youth with Developmental Difficulties", "the text has no 'where the assessment was made'", {}, CHILD + " čl. 33 st. 2"),
        ("the parent's statement that the child is not placed in an institution of health or social protection", "on the form in Prilog 2, which is part of this Rulebook", {}, ["Prilog 2", LABOUR + " čl. 111 st. 1"]),
        ("the medical documents for the child",),
        ("the court decision extending parental right, under the regulation on family relations", "the form of the request (Prilog 1) does not list this document", {}, ["Prilog 1", FAMILY])])
    a("5-1", OB, INST, "consider the request and documents and set the time of the assessment", ["after receiving them", stale], refs=["čl. 3 st. 2", "čl. 4"])
    a("5-2", OB, INST, "call the parent, and where needed also the child, for a detailed assessment of the child's need for increased parental care", "on the basis of the documents attached")
    a("6-1", OB, INST, "issue the finding and opinion on the child's need for increased parental care and the employed parent's need to work one half of full working time", "on the form in Prilog 3, which is part of this Rulebook", refs="Prilog 3")
    a("6-2", OB, INST, "state in the finding and opinion when the use of the right to work half of full working time by one of the parents starts and ends", "the text says what the finding contains", refs="čl. 6 st. 1")
    a("7", OB, INST, "deliver the finding and opinion to the applicant and to the employer of the parent", [PASSIVE, "as printed: 'iz člana 5.'; the finding and opinion are in čl. 6"], refs=["čl. 5", "čl. 6"])
    force(n, "8")


def nested(n, span):
    """The quote of the norm just added: an item with a list of its own, whose lines `Act.add` does not take."""
    start, end = span.split("|")
    text = n.paragraph("čl. 5", "2")
    i = text.index(start)
    n.out[-1]["quote"] = text[i:text.index(end, i) + len(end)]


def records(n):
    a = n.add
    a("1", DE, RULE, "prescribes the content and manner of keeping the records of beneficiaries of rights and services in child protection, and the form of the record", refs=CHILD + " čl. 50")
    a("2", OB, FUND, "keep the record of beneficiaries by sex, age, ethnic and religious affiliation, and by the social, health, educational and economic status of the family and the child", [PASSIVE, "čl. 3 gives the single record to the Fund and a record to the centre"], refs=["čl. 3", CHILD + " čl. 50 st. 3"])
    a("3-1", OB, FUND, "keep the single record of rights realised, beneficiaries and services given in child protection, through the electronic database of the child protection information system (JFDZ-IS)", refs=CHILD + " čl. 50 st. 1")
    a("3-2", OB, CENTRE, "keep the record of beneficiaries of rights and services in child protection in JFDZ-IS, and enter and process the data on its basis", ["as the first-instance body", MOVED], refs=MOVEDREF)
    a("3-3", OB, f"{FUND} and {CENTRE}", "keep the record of čl. 2 on the forms in Prilog 1, 2 and 3, which are part of this Rulebook", PASSIVE, refs=["čl. 2", "Prilog 1", "Prilog 2", "Prilog 3"])
    for i, right in enumerate([
        "aid for the equipment of a newborn", "maternity allowance (materinski dodatak)", "child allowance (dodatak na djecu)",
        "refund of pay compensation paid during maternity leave",
        "refund of pay compensation paid during work with half of full working time for increased care of a child up to three years of age",
        "refund of pay compensation paid during work with half of full working time for increased care of a child with developmental difficulties",
        "meeting the developmental needs of children", "pro-natal benefit for the third and fourth child"], 1):
        a(f"4-t{i}", OB, RECORD, f"contains data on the beneficiaries of: {right}", ["in accordance with the law", PASSIVE], refs=CHILD + f" čl. 10 tač. {i}")
    a("5-1", OB, RECORD, "contains the general data of the form in Prilog 1", refs="Prilog 1")
    a("5-2", DE, RECORD, "contains the general data of st. 1 in three groups: a natural person, the child, a legal person", refs="čl. 5 st. 1", quote="(2) Евиденција|податке:")
    a("5-2-t1", OB, RECORD, "contains general data on the natural person: identity number, the identification number (JIB) of foreign nationals with temporary stay, name, name of a parent, surname, sex, date of birth, date of death, address, postal code, place of permanent residence, current account number, telephone, e-mail address, nationality (nacionalnost), marital status, work status, educational status, religion",
      values={"count": 19})
    nested(n, "1) опште податке о физичком лицу:|19. вјероисповијест;")
    a("5-2-t2", OB, RECORD, "contains data on the child: order of birth, age, whether the child lives in the family, the child to whom the right relates (the ground of the right), a child of a multiple birth, date of death, state of health, status (guardianship; foster care with the share of its cost; child of a family that receives financial assistance), and data on the income of the family (personal receipts, movable property, income from property)",
      values={"count": 9})
    nested(n, "2) податке о дјетету:|- приход од имовине;")
    a("5-2-t3", OB, RECORD, "contains general data on the legal person: single identification number (JIB), sub-JIB, tax number (PIB), registration number, name, seat, giro account number, sector, municipality code, kind of revenue, budget code, organisational code, kind of activity, form of ownership, telephone, fax, e-mail address, authorised person, contact person",
      values={"count": 19})
    nested(n, "3) опште податке о правном лицу:|19. контакт особа.")
    a("6-1", OB, RECORD, "contains special data for each single right", "beside the general data of čl. 5", refs="čl. 5")
    a("6-2", DE, "special data of čl. 6 st. 1", "are those of the form in Prilog 2", refs=["čl. 6 st. 1", "Prilog 2"])
    a("6-3", OB, RECORD, "all changes of the data of st. 2 are entered in the record", PASSIVE, refs="čl. 6 st. 2")
    a("7-1", OB, CSTAFF, "enter the data in JFDZ-IS", MOVED, refs=MOVEDREF)
    a("7-2", PE, "workers of the first-instance body who work on realising rights of child protection", "have access to JFDZ-IS")
    a("7-3", OB, CSTAFF, "use, for access to JFDZ-IS, the access codes and passwords that the administrator sets at the request of the centre", ["the workers of st. 2", MOVED], refs=["čl. 7 st. 2", *MOVEDREF])
    a("7-4", OB, "workers of the first-instance body who work on realising rights of child protection", "use the access codes and passwords in accordance with the general act of the Fund on the use of JFDZ-IS", refs="čl. 7 st. 2")
    a("7-5", OB, CSTAFF, "use the single nomenclature and code systems", ["when entering data in JFDZ-IS", PASSIVE], refs="čl. 7 st. 1")
    a("8", PE, CENTRE, "have access to the data in JFDZ-IS", ["only for beneficiaries on whose rights it is competent to decide and of whom it keeps the record", MOVED], refs=MOVEDREF)
    a("9", PE, "Fund (workers; radnici Fonda)", "have access to JFDZ-IS, which the Fund owns", "using access codes and passwords in accordance with the general act of the Fund on the use of JFDZ-IS")
    a("10", OB, CENTRE, "draw up reports in line with its competences and needs", ["the reports that JFDZ-IS makes possible", MOVED], refs=MOVEDREF)
    a("11-1", OB, FUND, "keep records on all rights for each centre separately", quote="(1) Фонд води евиденције")
    a("11-1", PE, FUND, "have access to the records on all rights for each centre separately", quote="има приступ евиденцијама по свим правима за сваки Центар појединачно")
    a("11-2", PE, FUND, "have at its disposal reports on beneficiaries and rights at the level of the municipality and of Republika Srpska")
    a("11-3", OB, "reports on beneficiaries and rights (izvještaji)", "contain the data of the forms in Prilog 3", refs=["čl. 11 st. 2", "Prilog 3"])
    force(n, "12")


def carer(n):
    a = n.add
    a("1", DE, RULE, "prescribes the procedure for establishing the need for special care of a child with developmental difficulties given by a parent carer or carer", refs=CHILD + " čl. 36g st. 2")
    a("2", DE, "special care of a child with developmental difficulties (posebna njega)", "is all-day medical and non-medical action by the parent carer or carer to prevent the physical and mental neglect of the child")
    a("3", CO, f"{FIRST} and {SECOND}", "establish the need for special care of a child with developmental difficulties", "in accordance with the law governing social protection", refs=SOCIAL)
    a("4-1", PE, "parent or guardian, spouse or extramarital partner of the child's parent, and family member with whom the child and the parent live in a household", "file with the centre for social work the request to establish the need for special care of the child",
      ["the centre (centar za socijalni rad / služba socijalne zaštite) receives the request; the right itself is decided by the organisational unit of the Fund under the law (čl. 38)", "the family member of čl. 36b of the law (parents dead or absent) is not within these words"], refs=[CHILD + " čl. 36b", CHILD + " čl. 38"])
    a("4-2", OB, APPLICANT, "attach to the request the medical documents needed, earlier findings and opinions of the first- and second-instance expert commissions with the Barthel test, and other findings", ["according to the kind of impairment", PASSIVE])
    a("4-3", OB, FIRST, "establish the need for special care by issuing a finding and opinion on it")
    a("5-1", OB, COORD1, "collect the documents needed to establish the need for special care, deliver them to the president of the commission and do other tasks the commission needs")
    a("5-2", OB, CENTRE, "deliver, through the coordinator, the finding and opinion on the need for special care to the first-instance authority under the child protection law, the person with developmental difficulties, the parent or the guardian", refs=["čl. 5 st. 1", CHILD + " čl. 38"])
    a("6", OB, "party (stranka)", "file the appeal against the decision on the compensation for a parent carer or carer with the second-instance authority under the child protection law", "the party appeals", refs=CHILD + " čl. 42")
    a("7-1", OB, SECONDBODY, "deliver the appeal and all files on its subject to the coordinator of the second-instance expert commission", "the appeal against the decision on the compensation challenges the finding and opinion of the first-instance expert commission", refs="čl. 6")
    a("7-2", OB, COORD2, "deliver to the second-instance expert commission the complete documents needed to establish the need for special care", quote="(2) Координатор|другостепеној стручној комисији")
    a("7-2", OB, SECOND, "issue a finding and opinion on the need for special care of the child", "after the coordinator delivers the documents", quote="другостепена комисија|у развоју.")
    a("7-3", OB, COORD2, "deliver the finding and opinion of the second-instance expert commission to the second-instance authority", refs="čl. 7 st. 1")
    a("8", OB, FIRST, "issue the finding and opinion on the need for special care on Form 1 in Prilog 1, which is part of this Rulebook", refs="Prilog 1")
    a("9", OB, SECOND, "issue the finding and opinion on the need for special care on Form 2 in Prilog 2, which is part of this Rulebook", "in the appeal procedure", refs="Prilog 2")
    a("10", DE, "finding and opinion of the first- and second-instance expert commissions", "serve as evidence in the procedure for realising the right to the compensation for a parent carer or carer", "they establish the need for special care")
    force(n, "11")


if __name__ == "__main__":
    for slug, parts in [(LAW, support), (UNDER3, under_three), (DISABLED, disabled), (RECORDS, records), (CARER, carer)]:
        act = Act(slug)
        parts(act)
        act.write()
