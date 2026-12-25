import BihLaw.Defeasible

/-!
# BIH-1865 (rejected): a private founder of an institution in Županija Posavska where no special law speaks

Zakon o ustanovama (Narodne novine Županije Posavske 5/98):
* čl. 5: 'Ustanovu može osnovati domaća i strana fizička i pravna osoba, ako za obavljanje određene djelatnosti ili za određene ustanove nije zakonom
  drugačije određeno.'
* čl. 7 st. 1: 'Ustanovu može osnovati: 1. Županija, 2. općina …, 3. druga fizička i pravna osoba, ako je to zakonom izrijekom dopušteno, …'

The result turns on 'zakonom' in čl. 7 st. 1 item 3. Three readings:

* `anyLaw`: an express permission in any law, this one included. **Adopted.** Čl. 5 is such a permission ('može osnovati … fizička i pravna osoba'), so
  where no special law provides otherwise the condition of item 3 is met and nothing collides (`not_genuine`). The words allow it: where this law means
  another one it says so ('posebnim zakonom', čl. 34 st. 1; 'ovim Zakonom ili drugim zakonom', čl. 31), and item 3 does not. It keeps both articles in
  force: čl. 5 says who may found, čl. 7 lists the founders to whom čl. 8 and 12 refer.
* `otherLaw`: only a permission in another law. Then a genuine conflict (`genuine_if_other_law`), if the list of čl. 7 is also read as excluding everyone
  it does not admit.
* Čl. 7 is itself the 'zakon' that čl. 5 reserves. Then čl. 5 yields and the pair is settled (`settled_if_art7_reserved`). Not followed: čl. 5 reserves
  rules for 'određene djelatnosti' or 'određene ustanove', and čl. 7 is about all institutions; čl. 5 would never apply to anyone.

The adopted reading is an interpretation, not a proof. Its price is that item 3 adds no restriction of its own to čl. 5.
-/

namespace BihLaw.Findings.Bih1865

/-- What a special law says about private founders for the activity. A special law that excludes or restricts them is left out for both articles alike:
čl. 5 then gives way in its own words, and čl. 7 does not admit them either. -/
inductive SpecialLaw where
  | silent
  | expresslyAllows
  deriving DecidableEq, Repr

/-- A natural or legal person, alone or with others like it, other than the Županija and the municipalities, wants to found an institution. -/
structure Founding where
  specialLaw : SpecialLaw
  deriving DecidableEq, Repr

inductive Conduct where
  | found
  | refrain
  deriving DecidableEq, Repr

def lawSource (article : String) : Source :=
  { jurisdiction := .canton "Posavski", rank := .law, act := "Zakon o ustanovama"
    gazette := "Narodne novine Županije Posavske 5/98", article }

/-- Čl. 5 (quoted above). Conditions encoded: a natural or legal person; no special law provides otherwise (in the situation type). In force
1. 9. 1998 (čl. 71). -/
def anyoneMayFound : Norm Founding Conduct :=
  { source := lawSource "čl. 5"
    enacted := 19980901
    scope := fun _ => True
    deontic := .permission fun _ c => c = .found }

/-- 'zakonom izrijekom dopušteno', a permission in any law: a special law's, or that of čl. 5 where čl. 5 governs. -/
def anyLaw (s : Founding) : Prop :=
  s.specialLaw = .expresslyAllows ∨ anyoneMayFound.applies s

/-- 'zakonom izrijekom dopušteno', a permission in another law only. -/
def otherLaw (s : Founding) : Prop := s.specialLaw = .expresslyAllows

/-- Čl. 7 st. 1 item 3 (quoted above), read a contrario: a person other than the Županija and the municipalities founds only if a law expressly
allows it, on the reading `allowed` of these words. -/
def onlyIfAllowed (allowed : Founding → Prop) : Norm Founding Conduct :=
  { source := lawSource "čl. 7 st. 1 tač. 3"
    enacted := 19980901
    scope := fun _ => True
    deontic := .duty fun s c => c = .found → allowed s }

theorem anyone_applies (s : Founding) : anyoneMayFound.applies s :=
  Norm.applies_of_no_exceptions rfl trivial

/-- **BIH-1865 is no conflict** on the adopted reading: čl. 5 is the express permission čl. 7 st. 1 item 3 asks for. -/
theorem not_genuine : ¬ GenuineConflict anyoneMayFound (onlyIfAllowed anyLaw) := by
  intro ⟨s, ⟨_, _, _, _, hn⟩, _⟩
  exact hn fun _ => Or.inr (anyone_applies s)

/-- Reading not followed: only another law's permission counts. Witness: a private person founds a cultural institution and no special law speaks. -/
theorem genuine_if_other_law : GenuineConflict anyoneMayFound (onlyIfAllowed otherLaw) :=
  ⟨⟨.silent⟩,
    ⟨anyone_applies _, Norm.applies_of_no_exceptions rfl trivial, .found, rfl, fun h => SpecialLaw.noConfusion (h rfl)⟩,
    unsettled_within_act rfl rfl (fun _ => Iff.rfl) (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-- On every reading the two articles agree where a special law expressly allows private founders. -/
theorem no_collision_if_special_law_allows (s : Founding) (h : s.specialLaw = .expresslyAllows) :
    ¬ Collide anyoneMayFound (onlyIfAllowed otherLaw) s :=
  fun ⟨_, _, _, _, hn⟩ => hn fun _ => h

/-- Čl. 5 read as giving way to čl. 7 of the same law ('ako … nije zakonom drugačije određeno'). -/
def anyoneYielding : Norm Founding Conduct :=
  { anyoneMayFound with yields := fun src => src = lawSource "čl. 7 st. 1 tač. 3" }

/-- Reading not followed: čl. 7 is the 'zakon' čl. 5 reserves. The pair is then settled for čl. 7, so this reading leaves no conflict either. -/
theorem settled_if_art7_reserved : Settled (onlyIfAllowed otherLaw) anyoneYielding := by
  refine ⟨⟨.express, rfl, Or.inl rfl⟩, ?_⟩
  intro β hp
  cases β with
  | specialis => exact hp.2.2.2.elim fun _ h => h.2 trivial
  | posterior => exact hp.2.2.1 rfl
  | superior =>
    rcases hp.1 with ⟨_, h⟩ | ⟨h, _⟩ | h
    · exact Nat.lt_irrefl _ h
    · cases h
    · exact h
  | express =>
    rcases hp with h | h
    · exact h
    · exact h.1

end BihLaw.Findings.Bih1865
