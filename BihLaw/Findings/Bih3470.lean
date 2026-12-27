import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-3470: a person indicted by the International Tribunal for the former Yugoslavia who obeys its summons and is not convicted of a war crime: may not stand or be elected in Unsko-sanski kanton (Ustav USK čl. X.8) vs has the right to be elected (Izborni zakon BiH čl. 1.4 st. 1; Ustav Federacije BiH čl. V.5 st. 5)

Formalized in MH-2504.

* Ustav Unsko-sanskog kantona čl. X.8: 'Ni jedna osoba osuđena ili optužena od strane Međunarodnog suda za bivšu Jugoslaviju ne može biti kandidirana, izabrana ili
  imenovana na bilo koju izbornu ili neku drugu javnu funkciju u kantonu.'
* Izborni zakon Bosne i Hercegovine čl. 1.4 st. 1: 'Svaki državljanin Bosne i Hercegovine sa navršenih osamnaest (18) godina života ima pravo da glasa i da bude biran
  (u daljnjem tekstu: biračko pravo), u skladu s odredbama ovog zakona.' St. 2: he or she must be on the Central Voters' Register.
  Its own bars: čl. 1.6 st. 1 (serving a sentence of the Tribunal, or indicted by it and 'nije povinovala naredbi da se pojavi pred Sudom'), čl. 1.7 and 1.7a (the same for
  other courts), čl. 1.7b (convicted 'za zločin genocida, zločine protiv čovječnosti ili ratne zločine'), čl. 1.8 st. 1 (holders of certain posts must resign first).
* Ustav Federacije Bosne i Hercegovine čl. V.5 st. 5: 'Svaki birač može biti biran za kantonalnog poslanika.' Čl. IX.4 st. 3 bars whoever serves a sentence of the
  Tribunal, or was indicted by it and 'ne pojavi pred Sudom po njegovom pozivu'.

**The witness of the candidate is gone.** It was a person who had served a sentence for a war crime. Čl. 1.7b now bars that person too, for ever
(`no_collision_if_convicted_of_war_crime`). Two classes are left:
* the person indicted who appears before the Tribunal (`conflict`, `conflict_federal`); also one acquitted, if 'optužena' takes in whoever was ever indicted
  (`conflict_acquitted`; the words set no end, and the proof for the person still on trial does not need that reading);
* the person whom the Tribunal convicted of something that is no war crime, such as contempt, with no prison left to serve (`conflict_other_offence`): čl. X.8 asks only who convicted.

Modelling choices (as BIH-3507, on the like bar of Zeničko-dobojski kanton).
* **The right of čl. 1.4 st. 1 has the law's own limits only**: 'u skladu s odredbama ovog zakona'. A bar of a canton is none of them. That čl. 1.1 speaks of 'principi' for elections
  below the State does not take the right away. An inference; if cantons might add bars, nothing would collide (`no_conflict_if_cantons_may_add`).
* **Čl. X.8 is a standing rule**: it names no period and no body 'u prijelaznom periodu', unlike čl. X.1 to X.6 and X.9. That it stands in the chapter on transitional solutions decides nothing:
  the federal bar of čl. IX.4 st. 3 stands in such a chapter too. Were it transitional, nothing would collide today (`no_conflict_if_transitional`).
* For an appointed office čl. 1.4 grants nothing (`no_collision_if_appointed`).
* The exceptions of čl. 1.6 to 1.7a and IX.4 st. 3 are written wider than their words (every court); that can only remove cases.
* Within the canton's Constitution čl. V.A.4 st. 3 ('Svaki birač može biti biran za poslanika') gives way to čl. X.8, the narrower rule of the same act.
* Two or three legal orders, neither text yields. Čl. V.4 of the federal Constitution (cantonal constitutions 'moraju biti u skladu sa ovim ustavom') is `outranks`.
-/

namespace BihLaw.Findings.Bih3470

/-- A provision of the canton's Constitution. -/
def cantonal (article : String) : Source :=
  { jurisdiction := .canton "Unsko-sanski", rank := .constitution,
    act := "Ustav Unsko-sanskog kantona",
    gazette := "Službeni glasnik Unsko-sanskog kantona 1/04 (prečišćeni tekst; Sl. list 1/95, 2/97, Sl. glasnik 9/99, 5/00, 3/03, 11/03), 11/04",
    article }

/-- A provision of the Constitution of the Federation. -/
def federal (article : String) : Source :=
  { jurisdiction := .fbih, rank := .constitution,
    act := "Ustav Federacije Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 1/94, 13/97, 16/02, 22/02, 52/02, 60/02, 63/03, 9/04, 20/04, 33/04, 71/05, 72/05, 88/08",
    article }

/-- A provision of the state election law. -/
def election (article : String) : Source :=
  { jurisdiction := .state, rank := .law,
    act := "Izborni zakon Bosne i Hercegovine",
    gazette := "Službeni glasnik BiH 23/01, 7/02, 9/02, 20/02, 25/02, 4/04, 20/04, 25/05, 52/05, 65/05, 77/05, 11/06, 24/06, 32/07, 33/08, 37/08, 32/10, 18/13, 7/14, 31/16, 41/20, 38/22, 51/22, 67/22, 24/24",
    article }

inductive Office where
  /-- deputy of the canton's Assembly, elected by the voters -/
  | deputy
  /-- municipal councillor or mayor, elected by the voters -/
  | municipal
  /-- filled by a body of the canton or municipality -/
  | appointed
  deriving Repr, DecidableEq

/-- A person who stands for, or is to be chosen for, a public office in the canton. -/
structure Candidate where
  citizen : Bool
  age : Nat
  /-- On the Central Voters' Register (čl. 1.4 st. 2). -/
  registered : Bool
  office : Office
  /-- The choice falls in the canton's transitional period, before the first Assembly met. -/
  inTransition : Bool
  /-- Indicted by the Tribunal, and the case is still open. -/
  underIndictment : Bool
  /-- Indicted by the Tribunal and acquitted. -/
  acquitted : Bool
  /-- Convicted by the Tribunal, of whatever offence. -/
  convictedByTribunal : Bool
  /-- Convicted by any court of genocide, crimes against humanity or war crimes (čl. 1.7b). -/
  convictedOfWarCrime : Bool
  /-- Serving a sentence of a court named in čl. 1.6, 1.7 or 1.7a. -/
  servingSentence : Bool
  /-- Did not obey an order to appear before such a court. -/
  disobeyedOrder : Bool
  /-- Holds a post of čl. 1.8 st. 1 and has not resigned or acted as its law asks. -/
  incompatiblePost : Bool
  deriving Repr, DecidableEq

/-- Whom 'optužena' means: a person whose case is open, or whoever was ever indicted. -/
inductive Indicted where
  | openCase
  | ever
  deriving Repr, DecidableEq

def Indicted.Holds : Indicted → Candidate → Prop
  | .openCase, s => s.underIndictment = true
  | .ever, s => s.underIndictment = true ∨ s.acquitted = true

/-- Ustav USK čl. X.8 (quoted above). Condition encoded: convicted or indicted by the Tribunal. Conduct: whether the person is elected. Compliant: not elected. -/
def barred (r : Indicted) : Norm Candidate Bool :=
  { source := cantonal "čl. X.8"
    scope := fun s => s.convictedByTribunal = true ∨ r.Holds s
    deontic := .duty fun _ elected => elected = false }

/-- Izborni zakon čl. 1.4 st. 1, 2 (quoted above). Conditions encoded: a citizen of at least 18 on the register, at an election by the voters after the
transitional period (the law is of 2001). Its own bars are exceptions. Allowed: to be elected. -/
def rightToBeElected : Norm Candidate Bool :=
  { source := election "čl. 1.4 st. 1"
    scope := fun s => s.citizen = true ∧ 18 ≤ s.age ∧ s.registered = true ∧ s.office ≠ .appointed ∧ s.inTransition = false
    exceptions :=
      [{ source := election "čl. 1.6 st. 1, 1.7, 1.7a", holds := fun s => s.servingSentence = true ∨ s.disobeyedOrder = true },
       { source := election "čl. 1.7b", holds := fun s => s.convictedOfWarCrime = true },
       { source := election "čl. 1.8 st. 1", holds := fun s => s.incompatiblePost = true }]
    deontic := .permission fun _ elected => elected = true }

/-- Ustav FBiH čl. V.5 st. 5 (quoted above). Conditions encoded: a voter (citizen of age, on the register) and the office of a cantonal deputy. Čl. IX.4 st. 3 is an exception. -/
def everyVoter : Norm Candidate Bool :=
  { source := federal "čl. V.5 st. 5"
    scope := fun s => s.citizen = true ∧ 18 ≤ s.age ∧ s.registered = true ∧ s.office = .deputy
    exceptions := [{ source := federal "čl. IX.4 st. 3", holds := fun s => s.servingSentence = true ∨ s.disobeyedOrder = true }]
    outranks := fun src => (∃ n, src.jurisdiction = .canton n) ∧ src.rank = .constitution
    deontic := .permission fun _ elected => elected = true }

/-- Witness: a voter of fifty, indicted by the Tribunal, came to it when called and is on trial, not convicted; stands for the Assembly of the canton. -/
def accused : Candidate :=
  { citizen := true, age := 50, registered := true, office := .deputy, inTransition := false, underIndictment := true, acquitted := false,
    convictedByTribunal := false, convictedOfWarCrime := false, servingSentence := false, disobeyedOrder := false, incompatiblePost := false }

/-- The same voter after an acquittal. -/
def cleared : Candidate := { accused with underIndictment := false, acquitted := true }

/-- A voter whom the Tribunal only fined, for contempt. -/
def fined : Candidate := { accused with underIndictment := false, convictedByTribunal := true }

theorem right_applies {s : Candidate} (h : rightToBeElected.scope s) (h1 : s.servingSentence = false) (h2 : s.disobeyedOrder = false)
    (h3 : s.convictedOfWarCrime = false) (h4 : s.incompatiblePost = false) : rightToBeElected.applies s := by
  refine ⟨h, ?_⟩
  intro e he
  simp only [rightToBeElected, List.mem_cons, List.not_mem_nil, or_false] at he
  rcases he with rfl | rfl | rfl <;> simp [h1, h2, h3, h4]

theorem voter_applies : everyVoter.applies accused := by
  refine ⟨⟨rfl, by decide, rfl, rfl⟩, ?_⟩
  intro e he
  simp only [everyVoter, List.mem_cons, List.not_mem_nil, or_false] at he
  subst he
  simp [accused]

theorem unsettled (r : Indicted) : ¬ Settled rightToBeElected (barred r) ∧ ¬ Settled (barred r) rightToBeElected :=
  unsettled_of_order_ne (by simp [rightToBeElected, barred, election, cantonal]) (fun h => h) (fun h => h)

/-- The state law lets the person who is on trial and obeys the Tribunal be elected, the canton's Constitution forbids it. -/
theorem conflict : GenuineConflict rightToBeElected (barred .openCase) :=
  ⟨accused, ⟨right_applies ⟨rfl, by decide, rfl, by decide, rfl⟩ rfl rfl rfl rfl, Norm.applies_of_no_exceptions rfl (.inr rfl), true, rfl,
    fun h => nomatch (show true = false from h)⟩, unsettled _⟩

/-- So does the Constitution of the Federation, with which the canton's must conform (čl. V.4). -/
theorem conflict_federal : GenuineConflict everyVoter (barred .openCase) :=
  ⟨accused, ⟨voter_applies, Norm.applies_of_no_exceptions rfl (.inr rfl), true, rfl, fun h => nomatch (show true = false from h)⟩,
    unsettled_of_order_ne (by simp [everyVoter, barred, federal, cantonal]) (fun h => h) (fun h => h)⟩

/-- An acquitted person, if 'optužena' takes in whoever was ever indicted. -/
theorem conflict_acquitted : GenuineConflict rightToBeElected (barred .ever) :=
  ⟨cleared, ⟨right_applies ⟨rfl, by decide, rfl, by decide, rfl⟩ rfl rfl rfl rfl, Norm.applies_of_no_exceptions rfl (.inr (.inr rfl)), true, rfl,
    fun h => nomatch (show true = false from h)⟩, unsettled _⟩

/-- A person convicted by the Tribunal of an offence that is no war crime, on either reading of 'optužena'. -/
theorem conflict_other_offence (r : Indicted) : GenuineConflict rightToBeElected (barred r) :=
  ⟨fined, ⟨right_applies ⟨rfl, by decide, rfl, by decide, rfl⟩ rfl rfl rfl rfl, Norm.applies_of_no_exceptions rfl (.inl rfl), true, rfl,
    fun h => nomatch (show true = false from h)⟩, unsettled _⟩

/-- Control: whoever was convicted of a war crime has no right to be elected under the state law either, also after serving the sentence. -/
theorem no_collision_if_convicted_of_war_crime (r : Indicted) (s : Candidate) (h : s.convictedOfWarCrime = true) :
    ¬ Collide rightToBeElected (barred r) s :=
  not_collide_of_defeated_left ⟨_, .tail _ (.head _), h⟩

/-- Control: for an appointed office the state law grants no right. -/
theorem no_collision_if_appointed (r : Indicted) (s : Candidate) (h : s.office = .appointed) : ¬ Collide rightToBeElected (barred r) s :=
  fun hc => hc.1.1.2.2.2.1 h

/-- The reading not taken: čl. X.8 only for the transitional period. -/
def barredInTransition : Norm Candidate Bool :=
  { barred .ever with scope := fun s => s.inTransition = true ∧ (barred .ever).scope s }

/-- Control: on that reading nothing collides with the election law. -/
theorem no_conflict_if_transitional : ¬ GenuineConflict rightToBeElected barredInTransition := by
  rintro ⟨s, ⟨ha, hb, _⟩, _⟩
  have h1 : s.inTransition = false := ha.1.2.2.2.2
  have h2 : s.inTransition = true := hb.1.1
  rw [h1] at h2
  exact nomatch h2

/-- The other reading not taken: a canton's constitution may add bars to those of the election law. -/
def rightUnlessCantonBars (r : Indicted) : Norm Candidate Bool :=
  { rightToBeElected with exceptions := { source := cantonal "čl. X.8", holds := (barred r).scope } :: rightToBeElected.exceptions }

/-- Control: on that reading nothing collides. -/
theorem no_conflict_if_cantons_may_add (r : Indicted) : ¬ GenuineConflict (rightUnlessCantonBars r) (barred r) :=
  fun ⟨_, ⟨ha, hb, _⟩, _⟩ => ha.2 _ (.head _) hb.1

end BihLaw.Findings.Bih3470
