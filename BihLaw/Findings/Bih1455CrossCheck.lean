import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-1455, cross-check (MH-1372)

Second formalization, written without reading `BihLaw.Findings.Bih1455` or the finding's explanation
(`docs/method/cross-check.md`), from the claim in MH-1372 and the texts in `corpus/`.

**The texts.**

* FBiH Pravilnik o kancelarijskom poslovanju (96/19, 91/23) čl. 9 st. 1: "Svi predmeti i akti u kancelarijskom poslovanju iz
  nadležnosti organa iz člana 1. ovog pravilnika obavezno se razvrstavaju po klasifikacijskim oznakama utvrđenim ovim
  pravilnikom"; st. 3: the codes are "obilježene dvocifrenim brojevima od 01 do 45 … na jedinstven način".
* ŽZH Pravilnik o sadržaju i načinu obavljanja uredskog poslovanja (1/21) čl. 23 st. 1: "Svi predmeti i akti u uredskom
  poslovanju iz nadležnosti obveznika vođenja uredskog poslovanja obavezno se razvrstavaju po klasifikacijskim oznakama
  utvrđenim ovim Pravilnikom"; čl. 24 st. 1: the codes are "obilježene dvoznamenkastim brojevima od 01 do 49".
* Both define the code as "jedinstvena brojčana oznaka predmeta" (čl. 4 tač. k; čl. 5 tač. l): a file has one code.

**The lists.** Every federal group has a cantonal group of the same title. The cantonal list adds four: 03 Obrana, 09
Ombudsman, 10 Tijela za prekršaje, 16 Carine. So only 01 and 02 keep their number; the others move by 1, 3 or 4.

**Readings.**

* A subgroup (čl. 9 st. 6 and 7; čl. 24 st. 2, čl. 25) is written after the group's number and does not replace it, so the
  freedom to make subgroups does not reconcile the two lists. The conduct type has it.
* The federal rulebook binds cantonal and municipal bodies directly (čl. 1), as Zakon o organizaciji organa uprave u FBiH
  (35/05) čl. 153 st. 1 orders; čl. 145 st. 3 of that law has office work kept as that rulebook says. The cantonal law (9/06,
  6/20) čl. 131 st. 3 and 4 has it kept by cantonal regulations. Neither rulebook gives way to the other or to
  another regulation on the codes; čl. 154 of the federal law tells cantons to adapt their rules to it.
* Both keep out of the registers mail that is no official correspondence and files kept in a special register (federal čl. 29
  st. 5, čl. 36 st. 6; cantonal čl. 48 st. 7 and 8). These are exceptions of both norms and remove the same cases.
* Both leave files already registered before their application to the older rules (čl. 98; čl. 107).
-/

namespace BihLaw.Findings.Bih1455CrossCheck

open BihLaw

/-- Who keeps the register. -/
inductive Organ where
  | federalniOrganUprave
  | kantonalniOrganUprave
  | kantonalnaUpravnaOrganizacija
  | opcinskaIliGradskaSluzba
  /-- legislative or executive body of the canton, city or municipality, with its services -/
  | zakonodavniIliIzvrsniOrgan
  | pravnoLiceSJavnimOvlastenjima
  /-- cantonal, city or municipal public enterprise -/
  | javnoPreduzece
  /-- institution founded by a cantonal regulation -/
  | institucijaKantona
  /-- another legal person of public character -/
  | drugoPravnoLiceJavnogKaraktera
  deriving Repr, DecidableEq

/-- Federal čl. 1: "u federalnim i kantonalnim organima uprave, općinskim i gradskim službama za upravu i upravnim
organizacijama, te u zakonodavnim i izvršnim organima vlasti i njihovim stručnim i drugim službama i tijelima, kao i pravnim
licima sa javnim ovlaštenjima i drugim pravnim licima javnog karaktera". Public enterprises and institutions are read as
legal persons of public character (the law's čl. 145 st. 1 names "javna preduzeća i javne ustanove"). -/
def federalniObveznik : Organ → Prop := fun _ => True

/-- Cantonal čl. 1: "u tijelima uprave i upravnim organizacijama županije, grada i općine, gradskim i općinskim službama za
upravu, institucijama osnovanim županijskim propisom, županijskim, gradskim i općinskim javnim poduzećima i pravnim osobama s
javnim ovlastima"; čl. 2 adds the legislative and executive bodies and their services. -/
def zupanijskiObveznik : Organ → Prop
  | .federalniOrganUprave => False
  | .drugoPravnoLiceJavnogKaraktera => False
  | _ => True

/-- A file or act to be registered. `grupa` is the federal number of the group whose content the file (or its prevailing part,
čl. 9 st. 5, čl. 23 st. 3) falls under, where it also falls under the cantonal group of the same title. A file whose matter the
two lists put under different titles (public gatherings: federal 03, cantonal 05) is outside the type. -/
structure Predmet where
  organ : Organ
  /-- the body belongs to Županija Zapadnohercegovačka or to a city or municipality in it -/
  uZupaniji : Bool
  /-- the file is within the body's competence ("iz nadležnosti") -/
  izNadleznosti : Bool
  /-- day of registration, `YYYYMMDD` -/
  zaveden : Nat
  grupa : Nat
  /-- the item is official correspondence ("službena prijepiska"), not returned slips, internal papers, journals -/
  sluzbenaPrijepiska : Bool
  /-- a regulation has a special register kept for such files -/
  posebnaEvidencija : Bool
  deriving Repr, DecidableEq

/-- The code written in the register: the group's number, and the subgroup if the body made one. -/
structure Oznaka where
  skupina : Nat
  podskupina : Option Nat
  deriving Repr, DecidableEq

/-- The cantonal number (čl. 24 st. 1) of the group with the title of the federal group `n` (čl. 9 st. 3):
01, 02 the same; 03 Unutrašnji poslovi to 07 Pravobranilaštva are 04 to 08; 08 Sudski predmeti to 12 Porezi are 11 to 15;
13 Energija to 45 Drugi predmeti are 17 to 49. -/
def zupanijskiBroj (n : Nat) : Nat :=
  if n ≤ 2 then n else if n ≤ 7 then n + 1 else if n ≤ 12 then n + 3 else n + 4

def fbihAkt (clan : String) : Source :=
  { jurisdiction := .fbih, rank := .bylaw
    act := "Pravilnik o kancelarijskom poslovanju u Federaciji Bosne i Hercegovine"
    gazette := "Službene novine Federacije BiH 96/19, 91/23", article := clan }

def zzhAkt (clan : String) : Source :=
  { jurisdiction := .canton "Zapadnohercegovački", rank := .bylaw
    act := "Pravilnik o sadržaju i načinu obavljanja uredskog poslovanja u Županiji Zapadnohercegovačkoj"
    gazette := "Narodne novine Županije Zapadnohercegovačke 1/21", article := clan }

/-- FBiH Pravilnik čl. 9 st. 1 and 3, with čl. 1 (bodies) and čl. 98, 100 (applied from 1. 1. 2020 to files registered from
then). In force the eighth day after 20. 12. 2019. -/
def federalni : Norm Predmet Oznaka where
  source := fbihAkt "čl. 9 st. 1, 3"
  enacted := 20191228
  scope p := federalniObveznik p.organ ∧ p.izNadleznosti = true ∧ 20200101 ≤ p.zaveden ∧ 1 ≤ p.grupa ∧ p.grupa ≤ 45
  exceptions :=
    [ -- "U knjige evidencija ne zavode se pošiljke koje ne predstavljaju službenu prijepisku."
      ⟨fbihAkt "čl. 29 st. 5", fun p => p.sluzbenaPrijepiska = false⟩,
      -- "U djelovodnik se ne zavode predmeti i akti za koje se po važećim propisima vode posebne evidencije"
      ⟨fbihAkt "čl. 36 st. 6", fun p => p.posebnaEvidencija = true⟩ ]
  deontic := .duty fun p o => o.skupina = p.grupa

/-- ŽZH Pravilnik čl. 23 st. 1 and čl. 24 st. 1, with čl. 1, 2 (bodies) and čl. 107, 109 (files registered from its
application, the thirtieth day after 15. 1. 2021). -/
def zupanijski : Norm Predmet Oznaka where
  source := zzhAkt "čl. 23 st. 1, čl. 24 st. 1"
  enacted := 20210214
  scope p := zupanijskiObveznik p.organ ∧ p.uZupaniji = true ∧ p.izNadleznosti = true ∧ 20210214 ≤ p.zaveden ∧
    1 ≤ p.grupa ∧ p.grupa ≤ 45
  exceptions :=
    [ -- "U knjige evidencija ne upisuju se pošiljke koje ne predstavljaju službenu prepisku"
      ⟨zzhAkt "čl. 48 st. 7", fun p => p.sluzbenaPrijepiska = false⟩,
      -- "Ako se za određena pismena vodi posebna evidencija, … podaci o tom pismenu upisuju se u posebnu evidenciju"
      ⟨zzhAkt "čl. 48 st. 8", fun p => p.posebnaEvidencija = true⟩ ]
  deontic := .duty fun p o => o.skupina = zupanijskiBroj p.grupa

/-- From group 03 on, the two numbers always differ. -/
theorem brojevi_razliciti {n : Nat} (h : 3 ≤ n) : zupanijskiBroj n ≠ n := by
  unfold zupanijskiBroj
  split
  · omega
  · split
    · omega
    · split <;> omega

/-- Every file that both rulebooks govern collides, unless it is of group 01 or 02. -/
theorem collide_of_grupa {p : Predmet} (hf : federalni.applies p) (hz : zupanijski.applies p) (h : 3 ≤ p.grupa) :
    Collide federalni zupanijski p :=
  ⟨hf, hz, fun _ hc => brojevi_razliciti h (hc.2.symm.trans hc.1)⟩

/-- Control: constitutional files and files on regulations (01, 02) get one number under both. -/
theorem no_collision_01_02 {p : Predmet} (h : p.grupa ≤ 2) : ¬ Collide federalni zupanijski p :=
  fun hc => hc.2.2 ⟨p.grupa, none⟩ ⟨rfl, by show p.grupa = zupanijskiBroj p.grupa; simp [zupanijskiBroj, h]⟩

/-- A file on the budget that a cantonal ministry registers on 1 March 2022. -/
def witness : Predmet := ⟨.kantonalniOrganUprave, true, true, 20220301, 11, true, false⟩

/-- Witness: a cantonal ministry in Županija Zapadnohercegovačka registers a new file on the canton's budget. The ministry is a
'kantonalni organ uprave' (federal čl. 1) and a 'tijelo uprave županije' (cantonal čl. 1), and budgets are in the group
Finansije/Financije in both lists. The federal rulebook orders the code 11, the cantonal one 14 (its 11 is 'Sudski
predmeti'). A file has one code, and a subgroup does not change the group's number. The rulebooks are of different legal
orders and neither gives way, so nothing settles the pair. -/
theorem conflict : GenuineConflict federalni zupanijski :=
  ⟨witness, collide_of_grupa (by simp [Norm.applies, federalni, federalniObveznik, witness])
      (by simp [Norm.applies, zupanijski, zupanijskiObveznik, witness]) (by decide),
    unsettled_of_order_ne (by simp [federalni, zupanijski, fbihAkt, zzhAkt]) id id⟩

end BihLaw.Findings.Bih1455CrossCheck
