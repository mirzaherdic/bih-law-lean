import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0326: re-election of a rector or college director: elected for four years 'and may be re-elected' (Okvirni zakon o visokom obrazovanju čl. 18 st. 5) vs four years 'with the possibility of one more election' (RS Zakon o visokom obrazovanju čl. 57 st. 1)

Formalized in MH-573, on a stated reading of the framework (below), as MH-562 did for the staff pairs BIH-0325 and
BIH-0334; the other reading is proved to remove the collision.

Okvirni zakon o visokom obrazovanju u Bosni i Hercegovini (Službeni glasnik BiH 59/07, 59/09; the text in corpus is
59/07 with 59/09 applied by hand; 59/09 changed only čl. 6 and čl. 61), čl. 18:
* st. 1: 'Rektora javnog univerziteta bira senat na osnovu javnog konkursa.'
* st. 2: 'Za rektora može biti izabran nastavnik u naučnonastavnom zvanju redovnog profesora koji ispunjava uslove za
  to zvanje na univerzitetu na kojem se prijavljuje.'
* st. 3–4: the same for the director of a public college ('lice koje ispunjava uslove za nastavnika te visoke
  škole').
* st. 5: 'Rektor, odnosno direktor bira se na mandat od četiri godine i može biti ponovo izabran.'
čl. 22: 'Visokoškolske ustanove, u skladu s odredbama ovog zakona, imaju pravo: − izabrati svoja upravna i rukovodna
tijela i odrediti im mandat; …'. čl. 63 st. 1: harmonisation of RS laws with the framework; st. 2: 'Sva pitanja iz
oblasti visokog obrazovanja koja nisu regulirana ovim zakonom regulirat će se zakonima na nivou Republike Srpske i
kantona.'

Zakon o visokom obrazovanju (Službeni glasnik Republike Srpske 67/20, 107/24; in force 18 July 2020, čl. 152; 107/24
changed čl. 57 st. 2 only):
* čl. 56 st. 1: 'Rektora univerziteta, odnosno direktora visoke škole bira i razrješava senat tajnim glasanjem.'
  st. 2: 'Za rektora univerziteta može biti izabran redovni profesor, koji je u radnom odnosu sa punim radnim vremenom
  na tom univerzitetu.'
* čl. 57 st. 1: 'Rektor univerziteta, odnosno direktor visoke škole bira se na osnovu javnog konkursa na period od
  četiri godine, sa mogućnošću još jednog izbora.'
* čl. 139 st. 1 keeps the mandates of rectors elected under the earlier rules until they end and says nothing of
  counting them; the witness has all its elections under 67/20.

Modelling choices.
* Situation: a public university in Republika Srpska electing its rector, or a public college its director; the
  candidate's office (`rector` or `director`), how many times he has been elected to that office under the current RS
  law, and whether he meets the conditions for it (framework čl. 18 st. 2 and 4; RS čl. 56 st. 2–3; one flag, since
  the witness meets both).
* Conduct: whether the senate elects him (`Bool`).
* RS reading: 'sa mogućnošću još jednog izbora' allows one election after the first and excludes a third. Encoded as
  a prohibition of an election beyond the second.
* The framework reading (`Reading`), the finding's main doubt:
  - `.possibility` (the reading the conflict rests on): 'i može biti ponovo izabran' grants the possibility of
    re-election with no number. The framework counts where it means to (čl. 33 st. 1: 'bez mogućnosti reizbora',
    'isključivo ako postigne stepen trećeg ciklusa'), and here it fixes the mandate itself (four years) and adds the
    re-election to it without a limit; čl. 63 st. 2 leaves to RS law only what the framework does not regulate.
  - `.notExcluded`: the words only say that re-election is not excluded; how often is left to the law below (čl. 63
    st. 2). This reading is stronger here than for staff: čl. 22 indent 1 gives institutions the right to 'izabrati
    svoja upravna i rukovodna tijela i odrediti im mandat', which treats the mandate of governing bodies as a matter
    for regulation below the framework (though 'u skladu s odredbama ovog zakona', so within čl. 18 st. 5).
    `no_collision_notExcluded` proves there is then no collision anywhere: RS law allows the first re-election.
* Binding force: framework čl. 63 st. 1. Whether the State could bind the entities in higher education at all is a
  constitutional question this module does not decide; no clause of either act orders the norms
  (`unsettled_of_order_ne`).
-/

namespace BihLaw.Findings.Bih0326

/-- The offices of framework čl. 18 st. 5 and RS čl. 57 st. 1. -/
inductive Office where
  /-- Rector of a university. -/
  | rector
  /-- Director of a college (visoka škola). -/
  | director
  deriving Repr, DecidableEq

/-- A candidate for rector or director of a public higher education institution in Republika Srpska. -/
structure Candidate where
  /-- The office he stands for. -/
  office : Office
  /-- How many times he has been elected to that office so far (under the current RS law). -/
  elections : Nat
  /-- He meets the conditions for the office (framework čl. 18 st. 2, 4; RS čl. 56 st. 2, 3). -/
  eligible : Bool
  deriving Repr

/-- How framework čl. 18 st. 5 'i može biti ponovo izabran' is read. -/
inductive Reading where
  /-- A possibility of re-election with no number, which entity law may not cut. -/
  | possibility
  /-- Re-election is not excluded; the number is left to entity law (at least one re-election). -/
  | notExcluded
  deriving Repr, DecidableEq

def frameworkSource (article : String) : Source :=
  { jurisdiction := .state, rank := .law,
    act := "Okvirni zakon o visokom obrazovanju u Bosni i Hercegovini",
    gazette := "Službeni glasnik BiH 59/07, 59/09",
    article := article }

def rsSource (article : String) : Source :=
  { jurisdiction := .rs, rank := .law,
    act := "Zakon o visokom obrazovanju",
    gazette := "Službeni glasnik Republike Srpske 67/20, 107/24",
    article := article }

/-- Re-elections the reading guarantees, by the number of elections already held: any, or only the first. -/
def Reading.covers : Reading → Nat → Prop
  | .possibility, n => 1 ≤ n
  | .notExcluded, n => n = 1

/-- Framework čl. 18 st. 5 ('Rektor, odnosno direktor bira se na mandat od četiri godine i može biti ponovo
izabran'), with st. 1–4.

Conditions encoded: a rector or director (the situation type) who meets the conditions for the office and has been
elected to it before (the elections the reading covers). Allowed: election again. -/
def framework (r : Reading) : Norm Candidate Bool :=
  ({ source := frameworkSource "čl. 18 st. 5"
     applies := fun s => s.eligible = true ∧ r.covers s.elections
     allows := fun _ c => c = true } : Permission Candidate Bool).toNorm

/-- RS čl. 57 st. 1 ('na period od četiri godine, sa mogućnošću još jednog izbora').

Conditions encoded: a rector or director (the situation type) already elected twice to the office. Compliant: he is
not elected again. -/
def rsLimit : Norm Candidate Bool :=
  (fixes (rsSource "čl. 57 st. 1") (fun s => 2 ≤ s.elections) false).toNorm

/-- Witness: a full professor of the University of Banja Luka, employed there full time, elected rector in 2021 and
re-elected in 2025, applies in the 2029 competition and meets the conditions for the office. -/
def witness : Candidate := { office := .rector, elections := 2, eligible := true }

/-- The witness in words: on the `.possibility` reading framework čl. 18 st. 5 allows the senate to elect the rector a
third time; RS čl. 57 st. 1 allows one more election after the first only, so the third is unlawful there. Different
legal orders and no deferring clause: genuine. -/
theorem conflict : GenuineConflict (framework .possibility) rsLimit :=
  ⟨witness, ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, show 1 ≤ 2 by decide⟩,
    Norm.applies_of_no_exceptions rfl (show 2 ≤ 2 by decide),
    ⟨true, rfl, Bool.noConfusion⟩⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- The same for the director of a college standing for a third term. -/
theorem conflict_director : GenuineConflict (framework .possibility) rsLimit :=
  ⟨{ office := .director, elections := 2, eligible := true },
    ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, show 1 ≤ 2 by decide⟩,
      Norm.applies_of_no_exceptions rfl (show 2 ≤ 2 by decide),
      ⟨true, rfl, Bool.noConfusion⟩⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- On the `.notExcluded` reading there is no collision in any situation: the framework then guarantees only the
first re-election, which RS čl. 57 st. 1 allows. -/
theorem no_collision_notExcluded (s : Candidate) : ¬ Collide (framework .notExcluded) rsLimit s := by
  intro ⟨⟨⟨_, h1⟩, _⟩, ⟨h2, _⟩, _⟩
  change s.elections = 1 at h1
  change 2 ≤ s.elections at h2
  omega

/-- Control: a rector's first re-election collides with nothing on either reading. -/
theorem no_collision_first_reelection (r : Reading) :
    ¬ Collide (framework r) rsLimit { witness with elections := 1 } := by
  intro ⟨_, ⟨h, _⟩, _⟩
  exact absurd h (show ¬ 2 ≤ 1 by decide)

end BihLaw.Findings.Bih0326
