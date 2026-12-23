import BihLaw.Defeasible

/-!
# BIH-0842: the senate adopts the statute 'uz prethodno pribavljeno mišljenje upravnog odbora' (Okvirni zakon o visokom obrazovanju čl. 12 st. 2) vs only after a positive opinion of the board and the Ministry's consent (Kanton Sarajevo Zakon o visokom obrazovanju čl. 56 st. 1, 2)

Formalized in MH-818, on the binding force of the framework law taken by the certified BIH-0276, BIH-0326 and BIH-0330.

Okvirni zakon o visokom obrazovanju u Bosni i Hercegovini (Službeni glasnik BiH 59/07, 59/09).
* Čl. 12 st. 2: 'Statut donosi senat uz prethodno pribavljeno mišljenje upravnog odbora visokoškolske ustanove.' Čl. 16 st. 2
  repeats it among the senate's powers.
* Čl. 14 st. 2: the board 'daje mišljenje o statutu visokoškolske ustanove'.
* Čl. 12 st. 3: 'Statut svake visokoškolske ustanove mora biti usaglašen s ovim zakonom.'
* Čl. 63 st. 1: cantonal higher education laws 'uskladit će se s odredbama ovog zakona'; st. 2 leaves to them the questions
  'koja nisu regulirana ovim zakonom'.
* Čl. 65: the law does not concern theological faculties, colleges and academies.

Zakon o visokom obrazovanju (Službene novine Kantona Sarajevo 36/22, 28/25).
* Čl. 56 st. 1: 'Prijedlog statuta utvrđuje senat uz prethodno pozitivno mišljenje upravnog odbora visokoškolske ustanove.'
* St. 2: 'Nakon pribavljanja saglasnosti Ministarstva, senat donosi statut.' St. 3: the Ministry answers within 90 days of
  receiving the proposal; st. 4: if it does not, 'smatrat će se da je saglasnost data prećutno'.
* Čl. 61 st. 1 tač. c repeats the framework's words for the board ('uz prethodno pribavljeno mišljenje') and adds the
  Ministry's consent. Čl. 56 st. 1 is the stricter; whoever honours it honours both.

**The reading.** The framework names who adopts the statute (the senate) and what the board contributes (an opinion). An
opinion informs the body that decides; one without which that body may not decide is a consent, which the framework gives the
board nowhere. So the framework regulates the question and leaves the senate free to adopt after an unfavourable opinion.
The other reading, a minimum procedure to which a canton may add, is not taken; the finding's explanation records it.

Modelling choices.
* Situation: a higher education institution in the canton whose senate has a draft statute before it: the board's opinion, if
  obtained; whether the draft agrees with the framework law; the Ministry's answer, if any, and the days since it received the
  proposal.
* Conduct: whether the senate adopts the statute.
* KS čl. 56 st. 1 speaks of fixing the proposal. St. 2 and 3 let the senate adopt only what was so proposed, so without a
  positive opinion it cannot lawfully adopt.
* The two cantonal requirements are two norms: `conflict` rests on the board's opinion alone, `conflict_consent` on the
  Ministry's consent alone.
-/

namespace BihLaw.Findings.Bih0842

/-- A draft statute before the senate of a higher education institution in Kanton Sarajevo. -/
structure Draft where
  /-- The board's opinion: none yet, or given and positive (`some true`) or negative (`some false`). -/
  opinion : Option Bool
  /-- The draft agrees with the framework law (framework čl. 12 st. 3). -/
  agreesWithFramework : Bool
  /-- The Ministry's answer on consent: none yet, given or refused (KS čl. 56 st. 3). -/
  answer : Option Bool
  /-- Whole days since the Ministry received the proposal. -/
  daysAtMinistry : Nat
  /-- A theological faculty, college or academy (framework čl. 65). -/
  theological : Bool
  deriving Repr

/-- The Ministry has consented, expressly or by silence past the 90 days (KS čl. 56 st. 3–4). -/
def Draft.Consented (s : Draft) : Prop :=
  s.answer = some true ∨ (s.answer = none ∧ 90 < s.daysAtMinistry)

def frameworkSource (article : String) : Source :=
  { jurisdiction := .state, rank := .law,
    act := "Okvirni zakon o visokom obrazovanju u Bosni i Hercegovini",
    gazette := "Službeni glasnik BiH 59/07, 59/09", article }

def ksSource (article : String) : Source :=
  { jurisdiction := .canton "Sarajevo", rank := .law,
    act := "Zakon o visokom obrazovanju",
    gazette := "Službene novine Kantona Sarajevo 36/22, 28/25", article }

/-- Framework čl. 65: 'Odredbe ovog zakona ne odnose se na teološke fakultete, visoke teološke škole i akademije.' -/
def theologicalInstitution : Exception Draft :=
  { source := frameworkSource "čl. 65", holds := fun s => s.theological = true }

/-- Framework čl. 12 st. 2 (with st. 3): 'Statut donosi senat uz prethodno pribavljeno mišljenje upravnog odbora
visokoškolske ustanove.' Conditions encoded: the board's opinion has been obtained, whatever it says; the draft agrees with
the law. Exception: čl. 65. Allows: the senate adopts the statute. -/
def senateAdopts : Norm Draft Bool :=
  { source := frameworkSource "čl. 12 st. 2"
    scope := fun s => s.opinion.isSome = true ∧ s.agreesWithFramework = true
    exceptions := [theologicalInstitution]
    deontic := .permission fun _ adopts => adopts = true }

/-- KS čl. 56 st. 1: 'Prijedlog statuta utvrđuje senat uz prethodno pozitivno mišljenje upravnog odbora visokoškolske
ustanove.' Conditions encoded: none beyond the situation type (every institution's statute). Compliant: the senate adopts
only a statute whose proposal had the board's positive opinion. -/
def positiveOpinion : Norm Draft Bool :=
  { source := ksSource "čl. 56 st. 1"
    scope := fun _ => True
    deontic := .duty fun s adopts => adopts = true → s.opinion = some true }

/-- KS čl. 56 st. 2 (with st. 3–4): 'Nakon pribavljanja saglasnosti Ministarstva, senat donosi statut.' Conditions encoded:
none beyond the situation type. Compliant: the senate adopts only with the Ministry's consent, express or tacit. -/
def ministryConsent : Norm Draft Bool :=
  { source := ksSource "čl. 56 st. 2"
    scope := fun _ => True
    deontic := .duty fun s adopts => adopts = true → s.Consented }

/-- Witness: the board of a university in Sarajevo gives a negative opinion on a draft that agrees with the framework law
(a hypothetical case). -/
def witness : Draft :=
  { opinion := some false, agreesWithFramework := true, answer := none, daysAtMinistry := 0, theological := false }

theorem framework_applies : senateAdopts.applies witness :=
  ⟨⟨rfl, rfl⟩, by simp [senateAdopts, theologicalInstitution, witness]⟩

/-- In the witness the senate has the board's opinion, so the framework lets it adopt the statute; the opinion is negative,
so KS čl. 56 st. 1 does not. Different legal orders and no clause by which either yields: genuine. -/
theorem conflict : GenuineConflict senateAdopts positiveOpinion :=
  ⟨witness, ⟨framework_applies, Norm.applies_of_no_exceptions rfl trivial, true, rfl,
      fun h => absurd (h rfl) (by decide)⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- The weaker limb: the board's opinion is positive, the Ministry has had the proposal for 30 days and not answered. The
framework names no consent, so the senate may adopt; KS čl. 56 st. 2 makes it wait. -/
theorem conflict_consent : GenuineConflict senateAdopts ministryConsent :=
  ⟨{ witness with opinion := some true, daysAtMinistry := 30 },
    ⟨⟨⟨rfl, rfl⟩, by simp [senateAdopts, theologicalInstitution, witness]⟩,
      Norm.applies_of_no_exceptions rfl trivial, true, rfl,
      fun h => (h rfl).elim (fun h => absurd h (by decide)) (fun h => absurd h.2 (by decide))⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- Control: after a positive opinion nothing collides on the first limb. -/
theorem no_collision_positive (s : Draft) (h : s.opinion = some true) : ¬ Collide senateAdopts positiveOpinion s :=
  fun ⟨_, _, _, _, hn⟩ => hn fun _ => h

/-- Control: once the Ministry has consented, expressly or by silence, nothing collides on the second. -/
theorem no_collision_consented (s : Draft) (h : s.Consented) : ¬ Collide senateAdopts ministryConsent s :=
  fun ⟨_, _, _, _, hn⟩ => hn fun _ => h

/-- Control: a theological faculty is outside the framework law. -/
theorem no_collision_theological (s : Draft) (h : s.theological = true) : ¬ Collide senateAdopts positiveOpinion s :=
  not_collide_of_defeated_left ⟨theologicalInstitution, by simp [senateAdopts], h⟩

end BihLaw.Findings.Bih0842
