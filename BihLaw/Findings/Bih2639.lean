import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-2639: allowances of a police officer of the institutions of BiH moved to a post 80 km or more away: a right (PS čl. 90 st. 1) vs only with the residence more than 80 km from the new post (decision čl. 15 st. 1)

Formalized in MH-1922.

Zakon o policijskim službenicima Bosne i Hercegovine (Službeni glasnik BiH 27/04, 63/04, 5/06, 33/06, 58/06, 15/08, 63/08, 35/09, 7/12; the Parliamentary Assembly's unofficial consolidated text; "PS"):
* čl. 90 st. 1: 'Policijski službenik koji je prema članu 64. ovog zakona premješten na drugo radno mjesto, koje je 80 km ili više udaljeno od njegovog trenutnog radnog mjesta, ima pravo na naknade za privremeni interni
  premještaj.' St. 2: these are the costs of separate life and the allowance for suitable accommodation. St. 3 and 4: not for a transfer 'po ličnom zahtjevu' nor for the first assignment.
* čl. 94: 'Vijeće ministara u podzakonskom aktu utvrđuje kriterije, uslove i iznose naknada iz ovog odjeljka ovog zakona.'
* čl. 84 st. 2: the allowances of officers are those of the pay law.

Odluka o načinu i postupku ostvarivanja prava zaposlenih u institucijama Bosne i Hercegovine na troškove smještaja, naknadu za odvojeni život i naknadu za privremeno raspoređivanje (Službeni glasnik BiH 42/12 to 24/23; "the decision"),
made under čl. 30 and 37 st. 1 of the pay law; its preamble does not name PS čl. 94:
* čl. 15 st. 1: 'Policijski službenik koji je prema članu 64. Zakona o policijskim službenicima … privremeno premješten (raspoređen) na drugo radno mjesto ima pravo na mjesečnu naknadu za privremeno raspoređivanje, pod uslovom da
  mu je mjesto prebivališta udaljeno od njegovog trenutnog mjesta rada više od 80 km …'. St. 3 and 4 repeat the exceptions of PS čl. 90 st. 3 and 4. The distance is measured from address to address (čl. 2).
* Pay law čl. 56 st. 2: a head who approves an allowance contrary to such a bylaw is fined, so without the condition the allowance is refused.

Readings the proof rests on, each with the other one as a control.
* PS čl. 94 lets the Council of Ministers work out the conditions, not take the right from officers to whom čl. 90 gives it. This is the main doubt: 'uslove' stands in the text (`no_collision_if_condition_authorised`).
* PS čl. 84 st. 2 does not send the right of čl. 90 to the pay law and its bylaws: it would leave čl. 90 nothing (`not_genuine_if_referred`).

Modelling choices. Situation: an officer moved under PS čl. 64. Distances in whole kilometres. Conduct: the allowance is granted (`true`) or refused. The decision's čl. 17 (an official car, daily travel with paid transport)
does not touch the witness, who has neither.
-/

namespace BihLaw.Findings.Bih2639

open BihLaw

/-- A transfer of a police officer under PS čl. 64. -/
structure Transfer where
  /-- km from the old post to the new one -/
  postToPost : Nat
  /-- km from the officer's residence to the new post -/
  homeToPost : Nat
  /-- 'po ličnom zahtjevu' -/
  ownRequest : Bool
  /-- 'prvi put raspoređen na posao' -/
  firstAssignment : Bool
  deriving DecidableEq, Repr

def lawAct : String := "Zakon o policijskim službenicima Bosne i Hercegovine"

def psSource (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := lawAct,
    gazette := "Službeni glasnik BiH 27/04, 63/04, 5/06, 33/06, 58/06, 15/08, 63/08, 35/09, 7/12", article }

def decisionSource (article : String) : Source :=
  { jurisdiction := .state, rank := .bylaw,
    act := "Odluka o načinu i postupku ostvarivanja prava zaposlenih u institucijama Bosne i Hercegovine na troškove smještaja, naknadu za odvojeni život i naknadu za privremeno raspoređivanje",
    gazette := "Službeni glasnik BiH 42/12, 78/12, 51/13, 68/18, 79/22, 24/23", article }

/-- PS čl. 90 st. 1 (quoted above).

Conditions: moved under čl. 64 (the situation type); the new post 80 km or more from the old one. Exceptions: st. 3 and 4. Compliant: the allowance is granted. -/
def law : Norm Transfer Bool :=
  { source := psSource "čl. 90 st. 1"
    scope := fun t => 80 ≤ t.postToPost
    exceptions := [{ source := psSource "čl. 90 st. 3", holds := fun t => t.ownRequest = true },
      { source := psSource "čl. 90 st. 4", holds := fun t => t.firstAssignment = true }]
    deontic := .duty fun _ c => c = true }

/-- The decision, čl. 15 st. 1 (quoted above): what its condition demands where it is not met.

Conditions: moved under čl. 64 (the situation type); the residence not more than 80 km from the new post. Compliant: the allowance is refused. -/
def decision : Norm Transfer Bool :=
  { source := decisionSource "čl. 15 st. 1"
    scope := fun t => t.homeToPost ≤ 80
    deontic := .duty fun _ c => c = false }

theorem collide_of (t : Transfer) (hp : 80 ≤ t.postToPost) (hh : t.homeToPost ≤ 80) (hr : t.ownRequest = false) (hf : t.firstAssignment = false) :
    Collide law decision t := by
  refine ⟨⟨hp, fun e he hh' => ?_⟩, Norm.applies_of_no_exceptions rfl hh, fun _ ⟨h₁, h₂⟩ => Bool.noConfusion (h₁.symm.trans h₂)⟩
  simp only [law, List.mem_cons, List.not_mem_nil, or_false] at he
  rcases he with rfl | rfl
  · exact Bool.noConfusion (hr.symm.trans hh')
  · exact Bool.noConfusion (hf.symm.trans hh')

def witness : Transfer := { postToPost := 120, homeToPost := 60, ownRequest := false, firstAssignment := false }

/-- An officer lives between two posts 120 km apart, 60 km from each, and is ordered from one to the other: the law gives the allowance, the decision refuses it.
The decision stands below the law and neither text gives way to the other, so no reconciling rule decides. -/
theorem conflict : GenuineConflict law decision :=
  ⟨witness, collide_of witness (by decide) (by decide) rfl rfl, unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)⟩

/-- The same at the edge: posts exactly 80 km apart, the residence beside the old one ('80 km ili više' against 'više od 80 km'). -/
theorem collide_at_edge : Collide law decision { postToPost := 80, homeToPost := 80, ownRequest := false, firstAssignment := false } :=
  collide_of _ (by decide) (by decide) rfl rfl

/-- Control, the other reading of PS čl. 94: the condition of residence is one the law lets the Council of Ministers add. -/
def lawWithCondition : Norm Transfer Bool :=
  { law with scope := fun t => 80 ≤ t.postToPost ∧ 80 < t.homeToPost }

theorem no_collision_if_condition_authorised (t : Transfer) : ¬ Collide lawWithCondition decision t :=
  fun h => Nat.lt_irrefl _ (Nat.lt_of_lt_of_le h.1.1.2 h.2.1.1)

/-- Control, the other reading of PS čl. 84 st. 2: the whole matter is left to the pay law and its bylaws. -/
def lawReferred : Norm Transfer Bool :=
  { law with exceptions := [{ source := psSource "čl. 84 st. 2", holds := fun _ => True }] }

theorem not_genuine_if_referred : ¬ GenuineConflict lawReferred decision :=
  fun ⟨_, h⟩ => not_genuine_of_defeated (Or.inl ⟨_, List.mem_singleton.2 rfl, trivial⟩) h

end BihLaw.Findings.Bih2639
