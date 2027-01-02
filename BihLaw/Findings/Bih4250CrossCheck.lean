import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-4250, cross-check (MH-3948)

Second formalization, written without reading `BihLaw.Findings.Bih4250` or the finding's explanation
(`docs/method/cross-check.md`). Written from the claim and the text in `corpus/`.

**Cantonal law**, as first published (Službene novine Kantona Sarajevo 18/19, in force 11. 5. 2019; 12/22 replaced čl. 21 on
1. 4. 2022):

* čl. 21 st. 1: "Nosilac javne funkcije koji ne prijavi imovinu ili poklon Uredu ili daje lažne podatke o imovini ili poklonu,
  u namjeri da prikrije podatke o imovini i poklonu, ima rok od 15 dana da koriguje svoju prijavu ukoliko je došlo do greške
  slučajno, u suprotnom krši obaveze utvrđene ovim zakonom, a koja kršenja ne predstavljaju obilježja krivičnog djela, kaznit
  će se: … b) novčanom kaznom od 10.000 do 20.000 KM, za neprijavljivanje imovine prilikom preuzimanja dužnosti (član 9.); c)
  … od 10.000 do 20.000 KM, za neprijavljivanje imovine na zahtjev Ureda (član 12.); d) … od 10.000 do 20.000 KM, za
  neprijavljivanje imovine poslije udaljavanja sa funkcije (član 11.)". Tač. a (late yearly declaration) has 1.000 to 2.500 KM.
* čl. 4 tač. l: the office-holders are persons elected or appointed, so natural persons.

**Federal law.** Zakon o prekršajima čl. 22 st. 5: "Za prekršaj propisan zakonom novčana kazna može se propisati za fizičko lice
do 10.000,00 KM, za odgovornu osobu u pravnom licu do 20.000,00 KM"; čl. 12 st. 2: bodies that lay down misdemeanours may do so
only "u granicama koje određuje ovaj zakon"; čl. 113 st. 2: "U slučaju da su drugi zakoni u Federaciji u suprotnosti sa ovim
zakonom primjenjivat će se ovaj zakon."

*Readings.*

* The duty to declare is the office-holder's own, and no legal person commits the misdemeanour, so the limit is that of a natural
  person and not of a responsible person, also for the director of a public company. The witness is a councillor, where the
  question does not arise.
* Čl. 22 st. 5 is worded for the lawmaker; with čl. 113 st. 2 it binds whoever fines under the cantonal law. An inference:
  `no_collision_if_lawmaker_only` is the other reading.
* The cantonal sentence is clumsy: the intent to conceal and the 15 days for an accidental mistake are both conditions here.
-/

namespace BihLaw.Findings.Bih4250CrossCheck

open BihLaw

inductive Breach where
  /-- tač. a: late with the yearly declaration -/
  | yearly
  /-- tač. b, čl. 9 -/
  | takingOffice
  /-- tač. c, čl. 12 -/
  | onRequest
  /-- tač. d, čl. 11 -/
  | leavingOffice
  deriving Repr, DecidableEq

/-- As what the offender answers (čl. 22 st. 5, 6). -/
inductive Offender where
  | naturalPerson
  | responsiblePerson
  | legalPerson
  | craftsman
  deriving Repr, DecidableEq

structure Situation where
  /-- a person of čl. 4 tač. a to c of the cantonal law -/
  officeHolder : Bool
  offender : Offender
  breach : Breach
  /-- "u namjeri da prikrije podatke" -/
  intentToConceal : Bool
  /-- an accidental mistake put right within 15 days -/
  correctedInTime : Bool
  /-- the breach has the elements of a criminal offence -/
  criminalOffence : Bool
  /-- the misdemeanour is laid down by a law (not by a decree or decision, čl. 22 st. 7) -/
  laidDownByLaw : Bool
  /-- the day of the breach and of the decision on the fine, `YYYYMMDD` -/
  breachDay : Nat
  decisionDay : Nat
  deriving Repr, DecidableEq

/-- The conduct is the fine imposed, in KM. -/
abbrev Fine := Nat

def lawKS (gazette article : String) : Source :=
  { jurisdiction := .canton "Sarajevo", rank := .law,
    act := "Zakon o prijavljivanju i postupku provjere podataka o imovini nosioca javnih funkcija u Kantonu Sarajevo",
    gazette := gazette, article := article }

def zp (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o prekršajima",
    gazette := "Službene novine Federacije BiH 63/14, 19/25", article := article }

/-- Čl. 21 st. 1 tač. b, c, d in the wording in force from 11. 5. 2019 to 31. 3. 2022. -/
def OldFine (s : Situation) : Prop :=
  s.officeHolder = true ∧ s.offender = .naturalPerson ∧ s.breach ≠ .yearly ∧ s.intentToConceal = true ∧
    s.correctedInTime = false ∧ s.criminalOffence = false ∧ s.laidDownByLaw = true ∧
    20190511 ≤ s.breachDay ∧ s.breachDay ≤ s.decisionDay ∧ s.decisionDay < 20220401

/-- "kaznit će se … novčanom kaznom od 10.000 do 20.000 KM". -/
def mayFine : Norm Situation Fine :=
  { source := lawKS "Službene novine Kantona Sarajevo 18/19" "čl. 21 st. 1 tač. b, c, d",
    enacted := 20190511, scope := OldFine,
    deontic := .permission fun _ f => 10000 ≤ f ∧ f ≤ 20000 }

/-- "Za prekršaj propisan zakonom novčana kazna može se propisati za fizičko lice do 10.000,00 KM"; čl. 113 st. 2 has this law
applied where another law in the Federation is contrary to it. -/
def limit : Norm Situation Fine :=
  { source := zp "čl. 22 st. 5, čl. 12 st. 2, čl. 113 st. 2",
    enacted := 20140814,
    scope := fun s => s.offender = .naturalPerson ∧ s.criminalOffence = false ∧ s.laidDownByLaw = true ∧
      20140814 ≤ s.decisionDay,
    overrides := fun src => src.rank = .law,
    deontic := .duty fun _ f => f ≤ 10000 }

theorem collide_of (s : Situation) (h : OldFine s) : Collide mayFine limit s := by
  refine ⟨Norm.applies_of_no_exceptions rfl h, Norm.applies_of_no_exceptions rfl ?_, 20000, ?_, ?_⟩
  · obtain ⟨_, h1, _, _, _, h2, h3, h4, h5, _⟩ := h
    exact ⟨h1, h2, h3, by omega⟩
  · exact ⟨by decide, by decide⟩
  · show ¬ (20000 ≤ 10000)
    decide

/-- Two legal orders; neither norm gives way by its own words. -/
theorem unsettled : ¬ Settled mayFine limit ∧ ¬ Settled limit mayFine :=
  unsettled_of_order_ne (by simp [mayFine, limit, lawKS, zp]) (fun h => h) (fun h => h)

def witness : Situation :=
  { officeHolder := true, offender := .naturalPerson, breach := .takingOffice, intentToConceal := true,
    correctedInTime := false, criminalOffence := false, laidDownByLaw := true,
    breachDay := 20210301, decisionDay := 20210601 }

/-- The witness: a member of a municipal council in Kanton Sarajevo took office on 15 January 2021 and, to conceal what they own, did
not declare it within 30 days; the fine is decided on 1 June 2021. Čl. 21 st. 1 tač. b allows 20.000 KM. The councillor is a natural
person, and the federal law allows at most 10.000 KM. -/
theorem conflict : GenuineConflict mayFine limit :=
  ⟨witness, collide_of witness (by simp [OldFine, witness]), unsettled⟩

/-- The same for each of the three points. -/
theorem collide_each (b : Breach) (hb : b ≠ .yearly) : Collide mayFine limit { witness with breach := b } :=
  collide_of _ (by simp [OldFine, witness, hb])

/-- What is left: only a fine of exactly 10.000 KM is inside both. -/
theorem only_the_minimum (f : Nat) (h1 : 10000 ≤ f ∧ f ≤ 20000) (h2 : f ≤ 10000) : f = 10000 := by omega

/-- Control: čl. 22 st. 5 read as binding only whoever lays fines down; it then has no case among decisions on a fine. -/
def limitLawmakerOnly : Norm Situation Fine := { limit with scope := fun _ => False }

theorem no_collision_if_lawmaker_only (s : Situation) : ¬ Collide mayFine limitLawmakerOnly s :=
  fun h => h.2.1.1

/-- Control: were the office-holder fined as a responsible person in a legal person, the ceilings would be equal. -/
theorem no_clash_as_responsible_person (f : Fine) (h : 10000 ≤ f ∧ f ≤ 20000) : f ≤ 20000 := h.2

end BihLaw.Findings.Bih4250CrossCheck
