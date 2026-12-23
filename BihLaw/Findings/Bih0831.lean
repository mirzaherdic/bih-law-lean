import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0831: who may be elected rector: 'nastavnik u naučnonastavnom zvanju redovnog profesora' (Okvirni zakon o visokom obrazovanju čl. 18 st. 2) vs Kanton Sarajevo also admits a scientific adviser or an art-teaching full professor with a doctorate, and at a private university lower titles (Zakon o visokom obrazovanju čl. 63 st. 2, 3)

Formalized in MH-815.

Okvirni zakon o visokom obrazovanju u Bosni i Hercegovini (Službeni glasnik BiH 59/07, 59/09):
* čl. 18 st. 1: 'Rektora javnog univerziteta bira senat na osnovu javnog konkursa.' St. 2: 'Za rektora može biti izabran
  nastavnik u naučnonastavnom zvanju redovnog profesora koji ispunjava uslove za to zvanje na univerzitetu na kojem se
  prijavljuje.'
* čl. 27 st. 1: 'akademska zvanja, koja mogu biti nastavna, naučnonastavna ili umjetnička'; st. 2: 'Univerzitet dodjeljuje
  naučnonastavna i umjetnička zvanja'. Čl. 28 sets the conditions for the 'naučnonastavna zvanja', čl. 29 separately those
  for the 'umjetničkonastavna zvanja'.

Zakon o visokom obrazovanju (Službene novine Kantona Sarajevo 36/22, 28/25; 28/25 did not change these provisions):
* čl. 63 st. 2: 'Za rektora javnog univerziteta može biti izabran član akademskog osoblja koji ima izbor u naučno-nastavno
  zvanje redovnog profesora, naučno zvanje naučnog savjetnika ili u umjetničko-nastavno zvanje redovnog profesora sa
  odbranjenim doktoratom umjetnosti, odnosno nauka, koji je u radnom odnosu sa punim radnim vremenom na tom univerzitetu.'
* st. 3: for a private university 'član akademskog osoblja koji ima izbor u naučno-nastavno zvanje vanrednog ili redovnog
  profesora, naučno zvanje naučnog savjetnika ili višeg naučnog saradnika te u umjetničko-nastavno zvanje vanrednog ili
  redovnog profesora, koji je u radnom odnosu sa punim radnim vremenom na tom univerzitetu, uz podnošenje izjave …'
* čl. 3 tač. c: '"akademsko osoblje" znači lica koja su izabrana u akademska zvanja i učestvuju ili su angažovana u
  nastavnom, umjetničkom, naučnoistraživačkom ili umjetničkoistraživačkom radu …'; čl. 111 st. 1–2: academic titles are the
  scientific-teaching, art-teaching, teaching and art ones. Čl. 119 st. 2 forbids two *academic* titles at one institution.

A scientific title is not an academic one: Zakon o naučnoistraživačkoj djelatnosti (Službene novine Kantona Sarajevo 26/16)
čl. 20 st. 1 ('Naučna zvanja … su: a) naučni savjetnik; …') and st. 3–4 (engaged in teaching, 'bez priznavanja
naučnoistraživačkog zvanja kao akademskog zvanja'; 'ne stiče akademsko zvanje').

Modelling choices.
* Situation: a person stands for rector of a university in Kanton Sarajevo. Conduct: whether the senate elects (`Bool`).
* 'Član akademskog osoblja' is a condition of its own (`academic`: the academic title held, if any). So the candidate's
  first witness, a scientific adviser with no academic title, is outside KS st. 2 (`adviser_without_title`), and the witness
  here is an associate professor in a scientific-teaching title who is also a scientific adviser. Čl. 119 st. 2 does not
  bar the pair, since only one of the two is an academic title.
* Reading of framework čl. 18 st. 2: 'za rektora može biti izabran X' is a closed list, so nobody else may be elected. The
  next paragraph but one says the same of the director, and the condition would do nothing if anyone could be elected
  besides. Read as a bare permission it collides with nothing (`no_collision_open`).
* `artCounts`: whether a full professor in an art-teaching title counts as one 'u naučnonastavnom zvanju'. The framework
  keeps the two apart (čl. 27, 28, 29), so the reading taken for `conflict_art` is that he does not; `conflict` holds on
  either (`conflict_any_reading`), `no_collision_art` shows what the other reading removes.
* `reachesPrivate`: st. 2 has no word limiting it to public universities, but stands after st. 1, which is. The main theorem
  has a public university and does not depend on this; `conflict_private` rests on the general reading.
* Not modelled for either side: the competition and the vote.
* Theological institutions (framework čl. 65 st. 1) are not universities electing a rector: outside the situation type.
* Binding force: framework čl. 63 st. 1. Whether the State could bind the cantons in higher education is a constitutional
  question this module does not decide. No clause of either act orders the norms (`unsettled_of_order_ne`).
-/

namespace BihLaw.Findings.Bih0831

/-- Academic titles of a university that matter here (KS čl. 111 st. 2; framework čl. 27 st. 2). -/
inductive AcademicTitle where
  /-- Full professor in a scientific-teaching title. -/
  | fullScience
  /-- Associate professor in a scientific-teaching title. -/
  | associateScience
  /-- Full professor in an art-teaching title. -/
  | fullArt
  /-- Associate professor in an art-teaching title. -/
  | associateArt
  /-- Any lower title. -/
  | lower
  deriving Repr, DecidableEq

/-- Scientific titles that matter here (Zakon o naučnoistraživačkoj djelatnosti čl. 20 st. 1). -/
inductive ScientificTitle where
  /-- 'naučni savjetnik' -/
  | adviser
  /-- 'viši naučni saradnik' -/
  | seniorFellow
  deriving Repr, DecidableEq

/-- A person who stands for rector of a university in Kanton Sarajevo. -/
structure Candidate where
  /-- The university is public. -/
  isPublic : Bool
  /-- The academic title held; `none`: not a member of the academic staff (KS čl. 3 tač. c). -/
  academic : Option AcademicTitle
  /-- The scientific title held, if any. -/
  scientific : Option ScientificTitle
  /-- Has defended a doctorate of arts or sciences. -/
  doctorate : Bool
  /-- Employed full time at that university. -/
  fullTime : Bool
  /-- Has given the statement KS čl. 63 st. 3 asks for at a private university. -/
  statement : Bool
  /-- Meets that university's conditions for the title of full professor (framework čl. 18 st. 2). -/
  meetsConditions : Bool
  deriving Repr

/-- The two choices framework čl. 18 st. 2 leaves to the reader. -/
structure Reading where
  /-- An art-teaching full professor counts as one 'u naučnonastavnom zvanju'. -/
  artCounts : Bool
  /-- St. 2 also governs private universities. -/
  reachesPrivate : Bool
  deriving Repr

def frameworkSource (article : String) : Source :=
  { jurisdiction := .state, rank := .law,
    act := "Okvirni zakon o visokom obrazovanju u Bosni i Hercegovini",
    gazette := "Službeni glasnik BiH 59/07, 59/09",
    article := article }

def ksSource (article : String) : Source :=
  { jurisdiction := .canton "Sarajevo", rank := .law,
    act := "Zakon o visokom obrazovanju",
    gazette := "Službene novine Kantona Sarajevo 36/22, 28/25",
    article := article }

/-- 'nastavnik u naučnonastavnom zvanju redovnog profesora koji ispunjava uslove za to zvanje na univerzitetu na kojem se
prijavljuje'. -/
def Qualifies (r : Reading) (s : Candidate) : Prop :=
  (s.academic = some .fullScience ∨ (r.artCounts = true ∧ s.academic = some .fullArt)) ∧ s.meetsConditions = true

/-- The universities framework čl. 18 st. 2 governs. -/
def Reaches (r : Reading) (s : Candidate) : Prop := s.isPublic = true ∨ r.reachesPrivate = true

/-- Framework čl. 18 st. 2 as a closed list.

Conditions encoded: a university the paragraph governs, a candidate outside its words. Compliant: not elected. -/
def framework (r : Reading) : Norm Candidate Bool :=
  (fixes (frameworkSource "čl. 18 st. 2") (fun s => Reaches r s ∧ ¬ Qualifies r s) false).toNorm

/-- Framework čl. 18 st. 2 as a bare permission, the reading not taken: whoever qualifies may be elected. -/
def frameworkOpen (r : Reading) : Norm Candidate Bool :=
  ({ source := frameworkSource "čl. 18 st. 2"
     applies := fun s => Reaches r s ∧ Qualifies r s
     allows := fun _ c => c = true } : Permission Candidate Bool).toNorm

/-- KS čl. 63 st. 2.

Conditions encoded: a public university; a member of the academic staff; one of the three titles, the art one with a
doctorate; full-time employment there. Allowed: election. -/
def ksPublic : Norm Candidate Bool :=
  ({ source := ksSource "čl. 63 st. 2"
     applies := fun s => s.isPublic = true ∧ s.academic ≠ none ∧
       (s.academic = some .fullScience ∨ s.scientific = some .adviser ∨
         (s.academic = some .fullArt ∧ s.doctorate = true)) ∧
       s.fullTime = true
     allows := fun _ c => c = true } : Permission Candidate Bool).toNorm

/-- KS čl. 63 st. 3.

Conditions encoded: a private university; a member of the academic staff; one of the titles listed; full-time employment
there; the statement. Allowed: election. -/
def ksPrivate : Norm Candidate Bool :=
  ({ source := ksSource "čl. 63 st. 3"
     applies := fun s => s.isPublic = false ∧ s.academic ≠ none ∧
       (s.academic = some .fullScience ∨ s.academic = some .associateScience ∨
         s.scientific = some .adviser ∨ s.scientific = some .seniorFellow ∨
         s.academic = some .fullArt ∨ s.academic = some .associateArt) ∧
       s.fullTime = true ∧ s.statement = true
     allows := fun _ c => c = true } : Permission Candidate Bool).toNorm

/-- The reading taken: art titles are not scientific-teaching ones; nothing assumed about private universities. -/
def reading : Reading := { artCounts := false, reachesPrivate := false }

/-- Witness: an associate professor (scientific-teaching title) employed full time at a public university in Kanton
Sarajevo, who has also been elected scientific adviser under the law on scientific research. -/
def witness : Candidate :=
  { isPublic := true, academic := some .associateScience, scientific := some .adviser, doctorate := true,
    fullTime := true, statement := false, meetsConditions := false }

/-- The collision in the witness does not depend on how the framework's open choices are read. -/
theorem conflict_any_reading (r : Reading) : GenuineConflict (framework r) ksPublic :=
  ⟨witness,
    ⟨Norm.applies_of_no_exceptions rfl ⟨Or.inl rfl, fun h => Bool.noConfusion h.2⟩,
      Norm.applies_of_no_exceptions rfl ⟨rfl, by simp [witness], Or.inr (Or.inl rfl), rfl⟩,
      ⟨true, rfl, Bool.noConfusion⟩⟩,
    unsettled_of_order_ne (show Jurisdiction.state ≠ .canton "Sarajevo" by decide) (fun h => h) (fun h => h)⟩

/-- In the witness KS čl. 63 st. 2 lets the senate elect the candidate as a member of the academic staff with the title of
scientific adviser; framework čl. 18 st. 2 admits only a full professor in a scientific-teaching title. Different legal
orders and no deferring clause: genuine. -/
theorem conflict : GenuineConflict (framework reading) ksPublic := conflict_any_reading reading

/-- A full professor in an art-teaching title with a doctorate of arts, employed full time, who meets the conditions for
that title. -/
def artWitness : Candidate :=
  { isPublic := true, academic := some .fullArt, scientific := none, doctorate := true,
    fullTime := true, statement := false, meetsConditions := true }

/-- He too may be elected under KS law only, if art titles are not scientific-teaching ones. -/
theorem conflict_art : GenuineConflictAt (framework reading) ksPublic artWitness :=
  ⟨⟨Norm.applies_of_no_exceptions rfl
        ⟨Or.inl rfl, by simp [Qualifies, reading, artWitness]⟩,
      Norm.applies_of_no_exceptions rfl ⟨rfl, by simp [artWitness], Or.inr (Or.inr ⟨rfl, rfl⟩), rfl⟩,
      ⟨true, rfl, Bool.noConfusion⟩⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- If they are, the framework admits him as well. -/
theorem no_collision_art (p : Bool) :
    ¬ Collide (framework { artCounts := true, reachesPrivate := p }) ksPublic artWitness := by
  intro ⟨⟨⟨_, h⟩, _⟩, _⟩
  exact h ⟨Or.inr ⟨rfl, rfl⟩, rfl⟩

/-- An associate professor standing for rector of a private university. -/
def privateWitness : Candidate :=
  { isPublic := false, academic := some .associateScience, scientific := none, doctorate := true,
    fullTime := true, statement := true, meetsConditions := false }

/-- If framework čl. 18 st. 2 governs private universities too, KS čl. 63 st. 3 collides with it. -/
theorem conflict_private :
    GenuineConflictAt (framework { artCounts := false, reachesPrivate := true }) ksPrivate privateWitness :=
  ⟨⟨Norm.applies_of_no_exceptions rfl ⟨Or.inr rfl, fun h => Bool.noConfusion h.2⟩,
      Norm.applies_of_no_exceptions rfl
        ⟨rfl, by simp [privateWitness], Or.inr (Or.inl rfl), rfl, rfl⟩,
      ⟨true, rfl, Bool.noConfusion⟩⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- If it does not, KS čl. 63 st. 3 collides with nothing in it. -/
theorem no_collision_private (a : Bool) (s : Candidate) :
    ¬ Collide (framework { artCounts := a, reachesPrivate := false }) ksPrivate s := by
  intro ⟨⟨⟨h, _⟩, _⟩, ⟨⟨hp, _⟩, _⟩, _⟩
  cases h with
  | inl h => exact Bool.noConfusion (h.symm.trans hp)
  | inr h => exact Bool.noConfusion h

/-- Read as a bare permission, framework čl. 18 st. 2 forbids nobody, and two permissions never collide. -/
theorem no_collision_open (r : Reading) (s : Candidate) : ¬ Collide (frameworkOpen r) ksPublic s :=
  fun ⟨_, _, h⟩ => h

/-- A scientific adviser who holds no academic title is not a member of the academic staff (KS čl. 3 tač. c), so KS čl. 63
st. 2 does not admit him either: no collision there. -/
theorem adviser_without_title (r : Reading) :
    ¬ Collide (framework r) ksPublic { witness with academic := none } := by
  intro ⟨_, ⟨⟨_, h, _⟩, _⟩, _⟩
  exact h rfl

/-- Control: a full professor in a scientific-teaching title who meets the conditions is admitted by both. -/
theorem no_collision_full_professor (r : Reading) :
    ¬ Collide (framework r) ksPublic
      { witness with academic := some .fullScience, meetsConditions := true } := by
  intro ⟨⟨⟨_, h⟩, _⟩, _⟩
  exact h ⟨Or.inl rfl, rfl⟩

end BihLaw.Findings.Bih0831
