import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-1111 (rejected): board of a public secondary school chosen from the founder, the employees and the parents 'u skladu s Okvirnim zakonom' (Hercegovačko-neretvanski kanton Zakon o srednjoškolskom odgoju i obrazovanju čl. 61 st. 2, 6) vs four groups, the local community among them (state Okvirni zakon o osnovnom i srednjem obrazovanju čl. 51 st. 3)

Formalized in MH-927.

Okvirni zakon o osnovnom i srednjem obrazovanju u Bosni i Hercegovini (Službeni glasnik BiH 18/03), čl. 51 st. 3: 'Članovi
školskog odbora biraju se iz reda osoblja škole, osnivača škole, lokalne zajednice i roditelja, u skladu sa zakonom
propisanom procedurom, a po principu ravnopravne zastupljenosti predstavnika navedenih struktura.'

Zakon o srednjoškolskom odgoju i obrazovanju (Službene novine Hercegovačko-neretvanskog kantona 8/00, 4/04, 5/04, 8/06). **The
text is not from the gazette**: it is the unofficial consolidation of the canton's Ministry of Education. čl. 61 st. 1: 'Upravni
odbor može imati od pet (5) do trinaest (13) članova.' st. 2: 'Članovi Upravnog odbora biraju se iz reda radnika srednje škole,
osnivača i roditelja učenika, …'. st. 6: 'Članovi Školskog odbora biraju se iz reda osnivača, zaposlenika škole i roditelja
učenika u skladu s Okvirnim zakonom, Statutom škole i imenuju se aktom osnivača.' čl. 8a st. 2 defines 'Okvirni zakon' as the
framework law on primary and secondary education. čl. 5: 'Školski odbor ili upravni odbor' are two names of one body.

**Why it is settled.** St. 6 has the members chosen in accordance with the framework law. That law's only rule on where the
members are chosen from is čl. 51 st. 3, so the words send the very matter of the collision to it: a founder who leaves out the
fourth group does not choose the members 'u skladu s Okvirnim zakonom'. The clause is an express deference (`yields`). St. 1 to 4
are the text of 8/00, before there was a framework law; st. 5 to 7 were added after it. St. 6 repeats the subject and the three
groups of st. 2 for the same body and adds the reference, so both paragraphs are one rule here and the reference governs it.

**The other reading** (`Reference.procedureOnly`): the words govern only the manner of choosing, not the groups. Then the
collision would be genuine (`conflict_procedureOnly`). It is not taken: the framework law leaves the procedure to the cantons ('u
skladu sa zakonom propisanom procedurom'), so on that reading the reference would point to nothing.

The ŽZH twins BIH-0785 and BIH-0787 are proved because their articles fix every seat and have no such reference.

Modelling choices, as in BIH-0787: schools founded by a municipality are left out of the situation type; vocational schools
are an exception of the framework norm (63/08 čl. 16 st. 2, BIH-0353); the board of a private school is outside čl. 61 (čl. 66).
'Ravnopravna zastupljenost' is taken at its weakest, every group represented. The cantonal list is read as exhaustive, the
reading that favours the candidate; if it is not, nothing collides at all (`board_if_list_open`).
-/

namespace BihLaw.Findings.Bih1111

/-- A secondary school of the canton founded by the cantonal Government or another founder than a municipality (čl. 34 st. 3). -/
structure School where
  isPublic : Bool
  /-- an institution of vocational education and training (63/08 čl. 2 tač. b) -/
  vocational : Bool
  deriving Repr

/-- The members of the board, by the group they represent. -/
structure Board where
  founder : Nat
  staff : Nat
  parents : Nat
  community : Nat
  deriving Repr

def Board.size (b : Board) : Nat := b.founder + b.staff + b.parents + b.community

/-- What 'u skladu s Okvirnim zakonom' in čl. 61 st. 6 governs. -/
inductive Reference where
  /-- the choice of the members, the groups they come from included (the reading taken) -/
  | choice
  /-- only the manner of choosing them -/
  | procedureOnly
  deriving Repr, DecidableEq

def frameworkAct : String := "Okvirni zakon o osnovnom i srednjem obrazovanju u Bosni i Hercegovini"

/-- 63/08 čl. 16 st. 2, the later and special state rule on the boards of vocational institutions (BIH-0353). -/
def vocationalBoards : Exception School :=
  { source :=
      { jurisdiction := .state, rank := .law,
        act := "Okvirni zakon o srednjem stručnom obrazovanju i obuci u Bosni i Hercegovini",
        gazette := "Službeni glasnik BiH 63/08", article := "čl. 16 st. 2" }
    holds := fun s => s.vocational = true }

/-- Framework čl. 51 st. 3 (quoted above). Conditions encoded: every school (st. 1 'Svaka škola ima školski odbor'), vocational
institutions excepted. Compliant: each of the four groups is represented. -/
def framework : Norm School Board :=
  { source :=
      { jurisdiction := .state, rank := .law, act := frameworkAct,
        gazette := "Službeni glasnik BiH 18/03", article := "čl. 51 st. 3" }
    scope := fun _ => True
    exceptions := [vocationalBoards]
    deontic := .duty fun _ b => 1 ≤ b.staff ∧ 1 ≤ b.founder ∧ 1 ≤ b.community ∧ 1 ≤ b.parents }

/-- Cantonal čl. 61 st. 1, 2 and 6 (quoted above). Condition encoded: a public school (čl. 66 takes private ones out).
Compliant: five to thirteen members, all from the three groups. `yields`: 'u skladu s Okvirnim zakonom' (st. 6), on the
reading `r`. -/
def canton (r : Reference) : Norm School Board :=
  { source :=
      { jurisdiction := .canton "Hercegovačko-neretvanski", rank := .law,
        act := "Zakon o srednjoškolskom odgoju i obrazovanju",
        gazette := "Službene novine Hercegovačko-neretvanskog kantona 8/00, 4/04, 5/04, 8/06",
        article := "čl. 61 st. 1, 2 i 6" }
    scope := fun s => s.isPublic = true
    yields := fun src => r = .choice ∧ src.act = frameworkAct
    deontic := .duty fun _ b => 5 ≤ b.size ∧ b.size ≤ 13 ∧ b.community = 0 }

/-- A public gymnasium the Government of the canton founded. -/
def witness : School := { isPublic := true, vocational := false }

/-- Read as exhaustive, the cantonal list collides with the framework law whatever the reference governs. -/
theorem collide (r : Reference) : Collide framework (canton r) witness := by
  refine ⟨⟨trivial, ?_⟩, Norm.applies_of_no_exceptions rfl rfl, ?_⟩
  · intro e he
    simp only [framework, List.mem_singleton] at he
    subst he
    exact Bool.noConfusion
  · intro b ⟨hf, hc⟩
    have h1 : 1 ≤ b.community := hf.2.2.1
    have h2 : b.community = 0 := hc.2.2
    omega

/-- The cantonal rule defers to the framework law by its own words, and nothing points the other way. -/
theorem settled : Settled framework (canton .choice) := by
  refine ⟨⟨.express, rfl, Or.inl ⟨rfl, rfl⟩⟩, ?_⟩
  have hne : (canton .choice).source.jurisdiction ≠ framework.source.jurisdiction := by decide
  intro β hp
  cases β with
  | specialis => exact hne hp.1
  | posterior => exact hne hp.1
  | superior =>
    rcases hp.1 with h | h | h
    · exact hne h.1
    · exact absurd h.1 (by decide)
    · exact h
  | express =>
    rcases hp with h | h
    · exact h
    · exact h.1

/-- The rejection: with the reference of čl. 61 st. 6, no situation is a genuine conflict. -/
theorem not_genuine : ¬ GenuineConflict framework (canton .choice) :=
  fun ⟨_, h⟩ => not_genuine_of_settled (Or.inl settled) h

/-- What the rejection rests on: if the reference governed only the manner of choosing, the conflict would be genuine. -/
theorem conflict_procedureOnly : GenuineConflict framework (canton .procedureOnly) :=
  ⟨witness, collide _,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => Reference.noConfusion h.1)⟩

/-- If the list of three groups is not exhaustive (it does not say 'samo'), a board of five with a member for the local
community is within the size of st. 1, has all three groups, and meets the framework law. -/
theorem board_if_list_open :
    ∃ b : Board, 5 ≤ b.size ∧ b.size ≤ 13 ∧ 1 ≤ b.staff ∧ 1 ≤ b.founder ∧ 1 ≤ b.community ∧ 1 ≤ b.parents :=
  ⟨⟨1, 2, 1, 1⟩, by decide⟩

end BihLaw.Findings.Bih1111
