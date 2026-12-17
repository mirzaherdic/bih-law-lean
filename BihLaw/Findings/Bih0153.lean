import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0153 (rejected): medical rehabilitation in Serbia: a parallel option on a neurologist's proposal (Pravilnik o medicinskoj rehabilitaciji čl. 3 tač. 2, čl. 8 st. 1) vs treatment outside RS only after RS options are exhausted, on a tertiary consilium's proposal (ZZO čl. 62 st. 1, čl. 63 st. 1)

Zakon o obaveznom zdravstvenom osiguranju (RS; Službeni glasnik Republike Srpske 93/22, 132/22, 67/26; not an
official consolidated text, the corpus's consolidation; čl. 62 as replaced by 67/26, čl. 27, 43, 63 unchanged since
93/22) and the Правилник о условима и поступку за обезбјеђивање медицинске рехабилитације (Službeni glasnik
Republike Srpske 69/24, 53/26; 53/26 applied, čl. 2, 3 and 8 st. 1 unchanged by it), adopted by the Fund's
Management Board under ZZO čl. 43 st. 7. Formalized in MH-451.

The law. čl. 62 st. 1: 'Osiguranom licu se može na teret sredstava obaveznog zdravstvenog osiguranja odobriti
liječenje i/ili sprovođenje dijagnostičkih postupaka u zdravstvenoj ustanovi izvan Republike nakon što su iscrpljene
sve mogućnosti liječenja i dijagnostike u zdravstvenom sistemu Republike.' čl. 63 st. 1: 'Konzilijum zdravstvene
ustanove tercijarnog nivoa u Republici … daje Fondu prijedlog za odobravanje liječenja ili sprovođenja dijagnostičkog
postupka u zdravstvenoj ustanovi izvan Republike.' čl. 62 st. 8 leaves persons under 18 to the rules on children's
treatment abroad.

The rulebook. čl. 3: 'Уколико постоји потреба за одржавањем континуитета у лијечењу, осигураном лицу се у оквиру
индикационих подручја из члана 2. овог правилника обезбјеђује медицинска рехабилитација: 1) … у Републици Српској,
2) у специјализованој здравственој установи за медицинску рехабилитацију у Републици Србији, …'. čl. 8 st. 1: a
neurologist treating the underlying disease 'предлаже обезбјеђивање медицинске рехабилитације у специјализованој
здравственој установи за медицинску рехабилитацију у Републици Србији са којом Фонд има закључен уговор', after
early rehabilitation in hospital or physical rehabilitation in the community has not removed the functional
deficits; the Fund's commission of expert consultants, the branch head and, on appeal, the director decide
(st. 4–8).

Two readings of 'liječenje' in čl. 62–64.
* Taken to include medical rehabilitation (`Reading.includesRehabilitation`; the rulebook says rehabilitation 'се
  спроводи као лијечење', čl. 2 st. 2), čl. 62 st. 1 with čl. 63 st. 1 forbids, a contrario, approving care
  outside the Republic before RS options are exhausted or without a tertiary consilium's proposal, and the rulebook
  allows the approval of rehabilitation in Serbia on a neurologist's proposal with no such test
  (`literal_collides`).
* In the ZZO's own terms (`Reading.lawsTerms`), 'liječenje' and 'medicinska rehabilitacija' are two kinds of care.
  The law lists them apart every time it names them: čl. 27 tač. 2 ('… dijagnostičke procedure, liječenje,
  specijalističko-konsultativna zdravstvena zaštita i bolnička zdravstvena zaštita, kao i medicinska rehabilitacija
  …'), čl. 35 st. 2 ('dijagnostiku, liječenje, … ranu rehabilitaciju'), čl. 51 tač. 3 ('pregledi, liječenje i
  rehabilitacija'), čl. 71 tač. 19 ('dijagnostiku, liječenje, rehabilitaciju'); čl. 43 st. 1 defines medical
  rehabilitation against hospital treatment ('… koje nisu mogle biti ublažene ili otklonjene u okviru bolničkog
  liječenja …'). Rehabilitation has its own article with its own approval procedure (čl. 43 st. 2–5: the Fund's
  commission, the branch head, an appeal to the director) and leaves 'uslove i postupak za obezbjeđivanje medicinske
  rehabilitacije' to this rulebook (st. 7) with no territorial limit; the rulebook's Serbia path follows that
  procedure (čl. 8 st. 4–8), not that of čl. 63–64. The Minister's rulebook under čl. 57 st. 4 (106/23), which
  carries out čl. 62–64, has the law's scope ('лијечење и/или спровођење дијагностичког поступка', čl. 1) and
  never mentions rehabilitation. A bylaw's description of rehabilitation as carried out 'as treatment' cannot widen
  a term of the law. On this reading čl. 62–64 do not govern medical rehabilitation and the provisions never
  collide (`compatible`).

The law's own usage is consistent and the second reading is the act's. The finding is rejected. (Whether ZZO
čl. 43 st. 7 is a sufficient basis for rehabilitation outside the Republic at the Fund's expense, čl. 27 describing
the rights used in institutions in the Republic, is a question of the bylaw's legal basis, not a conflict between
the two norms read here; čl. 27 forbids nothing.)

Modelling choices.
* Situation: a request for care in a contracted specialised institution in the Republic of Serbia: whether the care
  is treatment or diagnostics, or medical rehabilitation; for rehabilitation, whether the conditions of the
  rulebook hold (continuity of treatment, a neurological disease, deficits left after early or community
  rehabilitation); who proposed it (a neurologist treating the underlying disease, or a tertiary consilium in RS);
  whether the options in RS are exhausted; and whether the person is under 18.
* Conduct: the Fund approves the care at the expense of insurance, or refuses.
* The law norm is the prohibition read a contrario from čl. 62 st. 1 and čl. 63 st. 1: outside the Republic, not
  before RS options are exhausted and not without a tertiary consilium's proposal. Its exception: čl. 62 st. 8
  (persons under 18). The rulebook norm is a permission (čl. 3 tač. 2, čl. 8 st. 1).
-/

namespace BihLaw.Findings.Bih0153

/-- The kind of care requested. -/
inductive Care where
  /-- 'liječenje i/ili sprovođenje dijagnostičkih postupaka' (ZZO čl. 62 st. 1). -/
  | treatmentOrDiagnostics
  /-- 'medicinska rehabilitacija' (ZZO čl. 27 tač. 2, čl. 43). -/
  | medicalRehabilitation
  deriving Repr, DecidableEq

/-- Who proposed the care. -/
inductive Proposer where
  /-- 'доктор медицине специјалиста неурологије који лијечи основну болест' (rulebook čl. 8 st. 1). -/
  | neurologist
  /-- 'Konzilijum zdravstvene ustanove tercijarnog nivoa u Republici' (ZZO čl. 63 st. 1). -/
  | tertiaryConsilium
  deriving Repr, DecidableEq

/-- A request for care in a contracted specialised institution in the Republic of Serbia. -/
structure Request where
  care : Care
  /-- Rulebook čl. 3 and čl. 8 st. 1: continuity of treatment needed, a neurological disease (čl. 2 st. 1 tač. 1),
  functional deficits left after early rehabilitation in hospital or physical rehabilitation in the community. -/
  rehabConditions : Bool
  proposer : Proposer
  /-- 'iscrpljene sve mogućnosti liječenja i dijagnostike u zdravstvenom sistemu Republike' (ZZO čl. 62 st. 1). -/
  rsOptionsExhausted : Bool
  under18 : Bool
  deriving Repr

inductive Decision where
  | approve
  | refuse
  deriving Repr, DecidableEq

/-- The readings of 'liječenje' in ZZO čl. 62–64. -/
inductive Reading where
  | includesRehabilitation
  | lawsTerms
  deriving Repr, DecidableEq

def zzoSource (article : String) : Source :=
  { jurisdiction := .rs, rank := .law, act := "Zakon o obaveznom zdravstvenom osiguranju",
    gazette := "Službeni glasnik Republike Srpske 93/22, 132/22, 67/26", article }

def rulebookSource (article : String) : Source :=
  { jurisdiction := .rs, rank := .bylaw,
    act := "Правилник о условима и поступку за обезбјеђивање медицинске рехабилитације",
    gazette := "Službeni glasnik Republike Srpske 69/24, 53/26", article }

/-- The care falls under 'liječenje i/ili sprovođenje dijagnostičkih postupaka', on a reading. -/
def coveredBy62 : Reading → Care → Bool
  | .includesRehabilitation, _ => true
  | .lawsTerms, c => c == .treatmentOrDiagnostics

/-- ZZO čl. 62 st. 8: "Ostvarivanje prava na liječenje za osigurana lica do navršenih 18 godina života uređeno je
propisima o liječenju i dijagnostici oboljenja, stanja i povreda djece u inostranstvu." -/
def children : Exception Request :=
  { source := zzoSource "čl. 62 st. 8", holds := fun r => r.under18 = true }

/-- ZZO čl. 62 st. 1 (a contrario): "Osiguranom licu se može na teret sredstava obaveznog zdravstvenog osiguranja
odobriti liječenje i/ili sprovođenje dijagnostičkih postupaka u zdravstvenoj ustanovi izvan Republike nakon što su
iscrpljene sve mogućnosti liječenja i dijagnostike u zdravstvenom sistemu Republike.", with čl. 63 st. 1
("Konzilijum zdravstvene ustanove tercijarnog nivoa u Republici … daje Fondu prijedlog za odobravanje liječenja ili
sprovođenja dijagnostičkog postupka u zdravstvenoj ustanovi izvan Republike.").

Conditions encoded: care the reading puts under čl. 62 (every request is outside the Republic), and the RS options
not exhausted or no tertiary consilium's proposal. Exception: persons under 18. Compliant: the Fund refuses. -/
def lawOutside (r : Reading) : Norm Request Decision :=
  { source := zzoSource "čl. 62 st. 1, čl. 63 st. 1 (a contrario)"
    scope := fun q => coveredBy62 r q.care = true ∧
      (q.rsOptionsExhausted = false ∨ q.proposer ≠ .tertiaryConsilium)
    exceptions := [children]
    deontic := .duty fun _ d => d = .refuse }

/-- Rulebook čl. 3 tač. 2 ("… осигураном лицу се у оквиру индикационих подручја из члана 2. овог правилника
обезбјеђује медицинска рехабилитација: … 2) у специјализованој здравственој установи за медицинску рехабилитацију у
Републици Србији") and čl. 8 st. 1 ("… доктор медицине специјалиста неурологије који лијечи основну болест
предлаже обезбјеђивање медицинске рехабилитације у специјализованој здравственој установи за медицинску
рехабилитацију у Републици Србији са којом Фонд има закључен уговор …").

Conditions encoded: medical rehabilitation, the rulebook's conditions, a neurologist's proposal. Allows: the Fund
approves. -/
def rulebookSerbia : Norm Request Decision :=
  { source := rulebookSource "čl. 3 tač. 2, čl. 8 st. 1"
    scope := fun q => q.care = .medicalRehabilitation ∧ q.rehabConditions = true ∧ q.proposer = .neurologist
    deontic := .permission fun _ d => d = .approve }

/-- An adult with a neurological disease, after early rehabilitation in hospital, proposed by the treating
neurologist for rehabilitation in a contracted Serbian institution; a contracted institution in RS could provide it. -/
def adultAfterStroke : Request :=
  { care := .medicalRehabilitation, rehabConditions := true, proposer := .neurologist,
    rsOptionsExhausted := false, under18 := false }

/-- If 'liječenje' included rehabilitation, the rulebook and the law would collide on the adult's request. -/
theorem literal_collides : Collide rulebookSerbia (lawOutside .includesRehabilitation) adultAfterStroke := by
  refine ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl⟩, ⟨⟨rfl, Or.inl rfl⟩, ?_⟩, .approve, rfl,
    fun h => Decision.noConfusion h⟩
  intro e he
  simp only [lawOutside, List.mem_cons, List.mem_nil_iff, or_false] at he
  subst he; simp [children, adultAfterStroke]

/-- In the law's terms, čl. 62–63 do not govern medical rehabilitation, and the two never collide. -/
theorem compatible (q : Request) : ¬ Collide rulebookSerbia (lawOutside .lawsTerms) q := by
  intro ⟨⟨⟨hc, _⟩, _⟩, ⟨⟨hl, _⟩, _⟩, _⟩
  rw [hc] at hl
  exact Bool.noConfusion hl

/-- So, on the act's reading, they are in no genuine conflict in any situation. -/
theorem no_genuine (q : Request) : ¬ GenuineConflictAt rulebookSerbia (lawOutside .lawsTerms) q :=
  fun h => compatible q h.1

end BihLaw.Findings.Bih0153
