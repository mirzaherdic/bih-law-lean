import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0474: a scholarship to an unrelated full-time student abroad: a recognised expense (FBiH Zakon o porezu na dobit čl. 11 st. 4) vs recognised only for schooling in Bosnia and Herzegovina (Pravilnik o primjeni Zakona o porezu na dobit čl. 30 st. 1 tač. a, a contrario)

Zakon o porezu na dobit (FBiH; Službene novine Federacije BiH 15/16, 15/20; the Tax Administration's unofficial
consolidation; 15/20 changed čl. 16, 18, 19 and 49 only, so čl. 8 and čl. 11 are the 15/16 text, in force since the
eighth day after its publication, čl. 62) and the Federal Minister of Finance's Pravilnik o primjeni Zakona o porezu na
dobit (Službene novine Federacije BiH 88/16, 11/17, 96/17, 94/19, 87/20, 33/22, 36/24, 84/24, 101/24, 43/25, 75/25,
39/26; the Tax Administration's consolidation of 3 June 2026, corrected after a comparison with 88/16 and the eleven
amending rulebooks), adopted under čl. 60 st. 1 of the law. No amending rulebook touches čl. 30 (read in MH-567: the
amending acts' instructions name čl. 1, 4, 12, 36, 41, 42, 47, 55, 57, 61, 62, 91, 93–95, 99, 101–119 and 121; 11/17,
a scan, writes čl. 1, 38, 89, 92, 107, 110 and 118 by `meta.json`), so čl. 30 st. 1 is the 88/16 text, in force
since the eighth day after its publication in 2016 (čl. 126). Formalized in MH-567.

Law čl. 8: 'Za utvrđivanje porezne osnovice priznaju se svi rashodi … ukoliko nije drugačije propisano ovim zakonom.'
čl. 11 st. 4: 'Porezno priznatim rashodom smatraju se i date stipendije učenicima i studentima, koji nisu povezana lica
sa poreznim obveznikom a na redovnom su školovanju, do iznosa koji ne podliježe oporezivanju prema propisima o porezu na
dohodak.' The amount the income tax rules do not tax (Zakon o porezu na dohodak čl. 6 tač. 7: 'mjesečne prihode na
osnovu stipendija učenika i studenata na redovnom školovanju, a najviše do iznosa od 75% prosječne neto plaće …') has
no place condition either.
Rulebook čl. 30 st. 1: 'Troškovi stipendije predstavljaju porezno priznate rashode ukoliko su kumulativno ispunjeni
sljedeći uslovi: a) stipendije se daju učenicima i studentima koji su na redovnom školovanju u Bosni i Hercegovini b)
stipendije se daju učenicima i studentima koja nisu povezane osobe u smislu člana 44. stav (3) Zakona c) pojedinačni
iznos stipendije ne prelazi iznos koji ne podliježe oporezivanju prema propisima o porezu na dohodak. …'

Modelling choices.
* Situation: a scholarship an FBiH profit taxpayer pays; whether the recipient is a pupil or student in regular
  (full-time) schooling, whether that schooling is in Bosnia and Herzegovina, whether the recipient is a person related
  to the taxpayer (law čl. 44 st. 3, which both texts name), and whether the amount is within the amount the income
  tax rules do not tax. Conduct: whether the taxpayer treats the scholarship as a recognised expense in its tax balance.
* Law čl. 11 st. 4 is a permission: 'smatraju se porezno priznatim rashodom' lets the taxpayer deduct the expense
  (čl. 8: recognised expenses enter the base).
* Rulebook čl. 30 st. 1 is read *a contrario* as a prohibition: the expense is recognised only 'ukoliko su kumulativno
  ispunjeni' the conditions, so a scholarship that fails tač. a is not a recognised expense. The words 'kumulativno' and
  'ukoliko' make the list exclusive; tač. c's second sentence shows the rulebook treats an expense outside the
  conditions as non-recognised. The prohibition's scope is a scholarship that fails tač. a only (tač. b and c hold), so
  the model asserts nothing the rulebook does not.
* Bylaw against law, neither yields: `unsettled_of_rank_ne`.
-/

namespace BihLaw.Findings.Bih0474

/-- A scholarship an FBiH profit taxpayer pays, as it appears in its tax balance. -/
structure Scholarship where
  /-- The recipient is a pupil or student in regular schooling ('na redovnom školovanju'). -/
  regularSchooling : Bool
  /-- That schooling is in Bosnia and Herzegovina. -/
  schoolingInBiH : Bool
  /-- The recipient is a person related to the taxpayer (law čl. 44 st. 3). -/
  related : Bool
  /-- The scholarship does not exceed the amount the income tax rules do not tax. -/
  withinUntaxedAmount : Bool
  deriving Repr

/-- How the taxpayer treats the scholarship in its tax balance. -/
structure Treatment where
  /-- It treats the scholarship as a recognised (deductible) expense. -/
  deducts : Bool
  deriving DecidableEq, Repr

def lawSrc (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o porezu na dobit",
    gazette := "Službene novine Federacije BiH 15/16, 15/20", article }

def rulebookSrc (article : String) : Source :=
  { jurisdiction := .fbih, rank := .bylaw, act := "Pravilnik o primjeni Zakona o porezu na dobit",
    gazette := "Službene novine Federacije BiH 88/16, 11/17, 96/17, 94/19, 87/20, 33/22, 36/24, 84/24, 101/24, 43/25, 75/25, 39/26",
    article }

/-- Law čl. 11 st. 4: "Porezno priznatim rashodom smatraju se i date stipendije učenicima i studentima, koji nisu
povezana lica sa poreznim obveznikom a na redovnom su školovanju, do iznosa koji ne podliježe oporezivanju prema
propisima o porezu na dohodak."

Conditions encoded: a scholarship paid to a pupil or student in regular schooling, not related to the taxpayer, within
the untaxed amount. Allowed: deducting it. -/
def recognised : Norm Scholarship Treatment :=
  { source := lawSrc "čl. 11 st. 4"
    scope := fun s => s.regularSchooling = true ∧ s.related = false ∧ s.withinUntaxedAmount = true
    deontic := .permission fun _ t => t.deducts = true }

/-- Rulebook čl. 30 st. 1 (a contrario): "Troškovi stipendije predstavljaju porezno priznate rashode ukoliko su
kumulativno ispunjeni sljedeći uslovi: a) stipendije se daju učenicima i studentima koji su na redovnom školovanju u
Bosni i Hercegovini …"

Conditions encoded: a scholarship to an unrelated pupil or student in regular schooling, within the untaxed amount
(tač. b and c hold), whose schooling is not in Bosnia and Herzegovina (tač. a fails). Compliant: it is not deducted. -/
def onlyInBiH : Norm Scholarship Treatment :=
  { source := rulebookSrc "čl. 30 st. 1 tač. a (a contrario)"
    scope := fun s => s.regularSchooling = true ∧ s.related = false ∧ s.withinUntaxedAmount = true ∧
      s.schoolingInBiH = false
    deontic := .duty fun _ t => t.deducts = false }

/-- Witness: a scholarship within the untaxed amount to an unrelated full-time student at a university abroad. -/
def witness : Scholarship :=
  { regularSchooling := true, schoolingInBiH := false, related := false, withinUntaxedAmount := true }

theorem collide : Collide recognised onlyInBiH witness :=
  ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl⟩,
    Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl, rfl⟩,
    ⟨⟨true⟩, rfl, fun h => Bool.noConfusion h⟩⟩

/-- The witness in words: an FBiH company pays a monthly scholarship of 500 KM, below the amount the income tax rules
do not tax, to a student unrelated to it who is enrolled full time at a university in Zagreb. Law čl. 11 st. 4 makes it
a recognised expense: unrelated student, regular schooling, within the untaxed amount. Rulebook čl. 30 st. 1 recognises
a scholarship only if all its conditions hold, and tač. a fails (the schooling is not in Bosnia and Herzegovina), so the
company may not deduct it. The rulebook forbids what the law allows. It is a bylaw of the law and neither yields, so no
reconciling rule decides (*lex superior* names the law). -/
theorem conflict : GenuineConflict recognised onlyInBiH :=
  ⟨witness, collide, unsettled_of_rank_ne (fun h => Rank.noConfusion h) (fun h => h) (fun h => h)⟩

/-- Control: a scholarship for schooling in Bosnia and Herzegovina is outside the rulebook's prohibition; the collision
is confined to schooling abroad. -/
theorem no_collision_in_BiH (s : Scholarship) (h : s.schoolingInBiH = true) :
    ¬ Collide recognised onlyInBiH s := by
  intro ⟨_, ⟨⟨_, _, _, hb⟩, _⟩, _⟩
  rw [h] at hb
  exact Bool.noConfusion hb

/-- Control: a scholarship to a related person is under neither provision (the law's paragraph does not recognise it). -/
theorem no_collision_if_related (s : Scholarship) (h : s.related = true) :
    ¬ Collide recognised onlyInBiH s := by
  intro ⟨⟨⟨_, hr, _⟩, _⟩, _, _⟩
  rw [h] at hr
  exact Bool.noConfusion hr

end BihLaw.Findings.Bih0474
