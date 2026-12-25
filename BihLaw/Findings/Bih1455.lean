import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-1455: the classification code of a case file of a cantonal or municipal body in Zapadnohercegovački kanton: the federal rulebook's codes 01 to 45 (FBiH Pravilnik o kancelarijskom poslovanju čl. 9) vs the cantonal rulebook's codes 01 to 49 (ŽZH Pravilnik o uredskom poslovanju čl. 23, 24)

Formalized in MH-1355. Federal rulebook: Službene novine Federacije BiH 96/19, 91/23, applied from 1. 1. 2020. Cantonal rulebook:
Narodne novine Županije Zapadnohercegovačke 1/21 (15. 1. 2021), in force on the thirtieth day after publication, 14. 2. 2021.
Each was issued under its own law on administrative bodies (FBiH 35/05 čl. 153; ŽZH 9/06, 6/20 čl. 131 st. 4).

Modelling choices.
* Situation: a case file ('predmet') a cantonal, city or municipal administrative body in the canton opens after 14. 2. 2021. Both
  rulebooks name these bodies (federal čl. 1, cantonal čl. 1).
* Conduct: the code number entered for the file. It is one number: both define it as the file's 'jedinstvena brojčana oznaka' (federal
  čl. 4 tač. k, cantonal čl. 5 tač. l), and it is a part of the number of every act in the file (federal čl. 51 st. (2), cantonal čl. 60
  st. (3)). Subgroup digits after it are left to each body and do not change it.
* Matter: the subject the file is wholly about. For a mixed file both rulebooks take the prevailing part 'po pravilu' (federal čl. 9
  st. (5), cantonal čl. 23 st. (3)); the witness is not mixed. Six of the groups are modelled, two of them with equal codes.
* Exception on each side: papers for which a special record is kept go into that record (federal čl. 29 st. (6), the former st. (5);
  cantonal čl. 48 st. (8)).
* Items that are no official correspondence (returned slips, internal papers, journals) are not entered at all (federal čl. 29 st. (5), cantonal
  čl. 48 st. (7)); they are not case files of the situation type (noted in the cross-check, MH-1372).
* Cantonal čl. 108 ends the application of the earlier cantonal acts 'kao i drugih propisa o obavljanju uredskog poslovanja koji se
  primjenjuju na području Županije'. It is given as `overrides` on its widest reading; a cantonal minister cannot end a federal
  regulation's application, so it decides nothing across the two legal orders.
* Whether the Federation may regulate the office work of cantonal bodies (its Constitution čl. III.1, III.4) is not modelled: no court
  has decided it, and both rulebooks are in force.
-/

namespace BihLaw.Findings.Bih1455

inductive Matter where
  /-- 'Ustavni predmeti' (both) -/
  | constitutional
  /-- 'Zakoni, drugi propisi i opći akti' (both) -/
  | legislation
  /-- 'Unutarnji - unutrašnji poslovi'; 'Unutarnji poslovi' -/
  | internalAffairs
  /-- 'Javna uprava i javne službe' (both) -/
  | publicAdministration
  /-- 'Finansije'; 'Financije' -/
  | finance
  /-- 'Obrazovanje' (both) -/
  | education
  deriving Repr, DecidableEq

/-- A file opened after 14. 2. 2021 by a cantonal, city or municipal administrative body in the canton. -/
structure CaseFile where
  matter : Matter
  /-- A special regulation has the body keep a record of its own for such papers. -/
  specialRecord : Bool
  deriving Repr

/-- The number entered as the file's classification code. -/
abbrev Code := Nat

/-- Federal čl. 9 st. (3): "01 - Ustavni predmeti", "02 - Zakoni, drugi propisi i opći akti", "03 - Unutarnji - unutrašnji poslovi",
"04 - Javna uprava i javne službe", "11 - Finansije", "34 - Obrazovanje". -/
def fbihCode : Matter → Code
  | .constitutional => 1
  | .legislation => 2
  | .internalAffairs => 3
  | .publicAdministration => 4
  | .finance => 11
  | .education => 34

/-- Cantonal čl. 24 st. (1): "a) 01. Ustavni predmeti", "b) 02. Zakoni, drugi propisi i opći akti", "d) 04. Unutarnji poslovi",
"e) 05. Javna uprava i javne službe", "lj) 14. Financije", "ljlj) 38. Obrazovanje" (03 is 'Obrana', which the federal list lacks). -/
def cantonCode : Matter → Code
  | .constitutional => 1
  | .legislation => 2
  | .internalAffairs => 4
  | .publicAdministration => 5
  | .finance => 14
  | .education => 38

def fbihSource (article : String) : Source :=
  { jurisdiction := .fbih, rank := .bylaw, act := "Pravilnik o kancelarijskom poslovanju u Federaciji Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 96/19, 91/23", article }

def cantonSource (article : String) : Source :=
  { jurisdiction := .canton "Zapadnohercegovački", rank := .bylaw,
    act := "Pravilnik o sadržaju i načinu obavljanja uredskog poslovanja u Županiji Zapadnohercegovačkoj",
    gazette := "Narodne novine Županije Zapadnohercegovačke 1/21", article }

/-- Federal čl. 9 st. (1): "Svi predmeti i akti u kancelarijskom poslovanju iz nadležnosti organa iz člana 1. ovog pravilnika obavezno
se razvrstavaju po klasifikacijskim oznakama utvrđenim ovim pravilnikom."

Exception, čl. 29 st. (6): "Ako se za određene akte vode posebne evidencije, a ne evidencije predviđene ovim pravilnikom, u tom slučaju
podaci o tom aktu upisuju se u posebnu evidenciju, u skladu sa propisom o toj evidenciji." -/
def fbihClassification : Norm CaseFile Code :=
  { source := fbihSource "čl. 9 st. 1, 3"
    enacted := 20191228
    scope := fun _ => True
    exceptions := [{ source := fbihSource "čl. 29 st. 6", holds := fun s => s.specialRecord = true }]
    deontic := .duty fun s code => code = fbihCode s.matter }

/-- Cantonal čl. 23 st. (1): "Svi predmeti i akti u uredskom poslovanju iz nadležnosti obveznika vođenja uredskog poslovanja obavezno se
razvrstavaju po klasifikacijskim oznakama utvrđenim ovim Pravilnikom."

Exception, čl. 48 st. (8): "Ako se za određena pismena vodi posebna evidencija, u tom slučaju podaci o tom pismenu upisuju se u posebnu
evidenciju, sukladno propisu o toj evidenciji, a ne u evidenciju predviđenu ovim pravilnikom." Overrides: čl. 108 (header). -/
def cantonClassification : Norm CaseFile Code :=
  { source := cantonSource "čl. 23 st. 1, čl. 24 st. 1"
    enacted := 20210214
    scope := fun _ => True
    exceptions := [{ source := cantonSource "čl. 48 st. 8", holds := fun s => s.specialRecord = true }]
    overrides := fun src => src.rank = .bylaw
    deontic := .duty fun s code => code = cantonCode s.matter }

theorem fbih_applies {s : CaseFile} (h : s.specialRecord = false) : fbihClassification.applies s := by
  refine ⟨trivial, fun e he hs => ?_⟩
  cases List.mem_singleton.mp he
  exact Bool.false_ne_true (h.symm.trans hs)

theorem canton_applies {s : CaseFile} (h : s.specialRecord = false) : cantonClassification.applies s := by
  refine ⟨trivial, fun e he hs => ?_⟩
  cases List.mem_singleton.mp he
  exact Bool.false_ne_true (h.symm.trans hs)

/-- Outside special records the two duties collide exactly where the two lists number the matter differently. -/
theorem collide_iff {s : CaseFile} (h : s.specialRecord = false) :
    Collide fbihClassification cantonClassification s ↔ fbihCode s.matter ≠ cantonCode s.matter :=
  ⟨fun hc e => hc.2.2 (fbihCode s.matter) ⟨rfl, e⟩,
   fun hne => ⟨fbih_applies h, canton_applies h, fun _ hc => hne (hc.1.symm.trans hc.2)⟩⟩

/-- A file on the execution of a municipality's budget. -/
def witness : CaseFile := { matter := .finance, specialRecord := false }

/-- The witness in words: a municipal finance service in the canton opens a file on the execution of the municipal budget, for which no
special record is kept. The federal rulebook has it entered under 11 ('Finansije'), the cantonal one under 14 ('Financije'; the federal 14
is 'Rudarstvo i industrija', the cantonal 11 'Sudski predmeti'). No number is both. The rulebooks belong to two legal orders and neither
yields to the other. -/
theorem conflict : GenuineConflict fbihClassification cantonClassification :=
  ⟨witness, (collide_iff rfl).mpr (by decide),
    unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) (fun h => h) (fun h => h)⟩

/-- No collision on a matter with the same number in both lists, such as constitutional matters. -/
theorem no_collision_constitutional : ¬ Collide fbihClassification cantonClassification { matter := .constitutional, specialRecord := false } :=
  fun h => (collide_iff rfl).mp h rfl

end BihLaw.Findings.Bih1455
