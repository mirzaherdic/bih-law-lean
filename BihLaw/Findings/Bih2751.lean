import BihLaw.Defeasible

/-!
# BIH-2751 (rejected): a trainee lawyer stands in for the lawyer (FBiH Zakon o advokaturi čl. 26 st. 1) vs a trainee may not engage in legal aid (čl. 84 st. 2 with čl. 4 tač. d)

Formalized in MH-1978 from the Parliament's text of the law as adopted (1/25; the gazette page was not read).

* Čl. 26 st. 1: 'U zastupanju stranke, pod uvjetima predviđenim zakonom, advokata smije zamijeniti advokatski stručni saradnik i advokatski pripravnik koji radi u njegovoj kancelariji ili kancelariji advokata koji ga zamjenjuje.'
  St. 2: the lawyer answers for the trainee's omissions.
* Čl. 84 st. 1: the trainee works 'po uputama i u okviru ovlaštenja dobivenih od advokata'. St. 2: 'Advokatski pripravnik ne može se baviti pružanjem pravne pomoći iz člana 4. ovog zakona.'
* Čl. 4 lists what the profession comprises, tač. d: 'zastupanje i odbranu'.
* Čl. 5 st. 1: 'Pružanjem pravne pomoći kao zanimanjem mogu se baviti samo advokati, osim ako posebnim zakonom nije drugačije propisano.'
* Čl. 76 st. 1: the trainee is trained 'radom na pravnim poslovima u advokatskoj kancelariji'.
* The 'uvjeti predviđeni zakonom' in civil proceedings: Zakon o parničnom postupku (53/03) čl. 306: 'Advokata kojem je stranka izdala punomoć može, uz izričito ovlaštenje stranke, zamjenjivati drugi advokat, a pred sudom prvog stepena
  stručni saradnik i advokatski pripravnik koji je kod njega zaposlen.'

**The reading taken** (`not_genuine`): 'baviti se pružanjem pravne pomoći' in čl. 84 st. 2 means what it means in čl. 5 st. 1, practising it as one's own occupation. Work in the lawyer's place and on the lawyer's responsibility is not that.
An inference: čl. 84 st. 2 leaves out 'kao zanimanjem'. For it: the same words in čl. 5; čl. 84 st. 1 just before, on work within the lawyer's authority; čl. 76 st. 1 and čl. 26 st. 2; and čl. 4 also lists drafting and advice, so a ban on every act of
čl. 4 would leave the trainee no legal work to be trained by.

**The reading not taken**, every act of čl. 4 in whatever capacity: for the trainee alone čl. 26 st. 1 is then the narrower rule and prevails (`settled_if_every_act`), and otherwise it would never apply to a trainee. Only with the associates of čl. 26
counted in do the conditions cross and the conflict become genuine (`conflict_if_every_act_and_list_whole`).
-/

namespace BihLaw.Findings.Bih2751

open BihLaw

inductive Person where
  /-- advokatski stručni saradnik -/
  | associate
  /-- advokatski pripravnik -/
  | trainee
  deriving DecidableEq, Repr

/-- The legal aid of čl. 4. -/
inductive Aid where
  /-- tač. d: 'zastupanje i odbranu' -/
  | representation
  /-- tač. a, b, c, e and f: advice, drafting, mediation and other legal aid -/
  | other
  deriving DecidableEq, Repr

/-- An act of legal aid that falls to be done in civil proceedings for a client who gave a lawyer a power of attorney. -/
structure Task where
  person : Person
  aid : Aid
  /-- čl. 26 st. 1 and ZPP čl. 306: employed with the lawyer replaced -/
  employedWithLawyer : Bool
  /-- ZPP čl. 306: 'uz izričito ovlaštenje stranke' -/
  clientAuthorised : Bool
  /-- ZPP čl. 306: 'pred sudom prvog stepena' -/
  firstInstance : Bool
  deriving DecidableEq, Repr

inductive Conduct where
  /-- does it in the lawyer's place, under the lawyer's instructions and responsibility -/
  | inLawyersPlace
  /-- does it as an occupation of their own -/
  | ownOccupation
  | refrains
  deriving DecidableEq, Repr

def src (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o advokaturi Federacije Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 1/25", article }

/-- Čl. 26 st. 1 (quoted above), with the conditions of ZPP čl. 306. Allowed: to replace the lawyer. -/
def maySubstitute : Norm Task Conduct :=
  { source := src "čl. 26 st. 1"
    scope := fun s => s.aid = .representation ∧ (s.person = .associate ∨ s.person = .trainee) ∧
      s.employedWithLawyer = true ∧ s.clientAuthorised = true ∧ s.firstInstance = true
    deontic := .permission fun _ c => c = .inLawyersPlace }

/-- Čl. 84 st. 2 (quoted above). Condition: a trainee, any legal aid of čl. 4. Compliant: not practising it as an occupation of their own (the words of čl. 5 st. 1). -/
def noPractice : Norm Task Conduct :=
  { source := src "čl. 84 st. 2"
    scope := fun s => s.person = .trainee
    deontic := .duty fun _ c => c ≠ .ownOccupation }

/-- The rejection: a trainee who replaces the lawyer does not practise an occupation of their own, so nothing collides. -/
theorem not_genuine : ¬ GenuineConflict maySubstitute noPractice := by
  rintro ⟨_, ⟨_, _, c, hp, hn⟩, _⟩
  have hp : c = .inLawyersPlace := hp
  subst hp
  exact hn (fun h => Conduct.noConfusion h)

/-! ## The reading not taken: čl. 84 st. 2 forbids every act of čl. 4 -/

/-- Čl. 84 st. 2 as a ban on every act of legal aid, in whatever capacity. -/
def noAct : Norm Task Conduct :=
  { noPractice with deontic := .duty fun _ c => c = .refrains }

/-- Čl. 26 st. 1 for the trainee alone. -/
def traineeMaySubstitute : Norm Task Conduct :=
  { maySubstitute with
    scope := fun s => s.aid = .representation ∧ s.person = .trainee ∧
      s.employedWithLawyer = true ∧ s.clientAuthorised = true ∧ s.firstInstance = true }

/-- A trainee, authorised by the client, is sent by the lawyer who employs them to a first-instance hearing. -/
def witness : Task :=
  { person := .trainee, aid := .representation, employedWithLawyer := true, clientAuthorised := true, firstInstance := true }

/-- Control: the trainee's rule collides with such a ban, but every case of it is a case of the ban, so it is the special rule and prevails. -/
theorem settled_if_every_act :
    Collide traineeMaySubstitute noAct witness ∧ Settled traineeMaySubstitute noAct :=
  ⟨⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl, rfl, rfl⟩, Norm.applies_of_no_exceptions rfl rfl,
      .inLawyersPlace, rfl, fun h => Conduct.noConfusion h⟩,
    settled_specialis_within_act rfl rfl rfl
      ⟨fun _ h => h.2.1, { witness with aid := .other }, rfl, fun h => Aid.noConfusion h.1⟩
      (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-- Control: with such a ban, and čl. 26 st. 1 compared with its associates counted in, neither rule is narrower and the conflict would be genuine. -/
theorem conflict_if_every_act_and_list_whole : GenuineConflict maySubstitute noAct :=
  ⟨witness,
    ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, .inr rfl, rfl, rfl, rfl⟩, Norm.applies_of_no_exceptions rfl rfl,
      .inLawyersPlace, rfl, fun h => Conduct.noConfusion h⟩,
    unsettled_within_act_of_incomparable rfl
      (not_moreSpecific_of (t := { witness with person := .associate }) ⟨rfl, .inl rfl, rfl, rfl, rfl⟩ (fun h => Person.noConfusion h))
      (not_moreSpecific_of (t := { witness with aid := .other }) rfl (fun h => Aid.noConfusion h.1))
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

end BihLaw.Findings.Bih2751
