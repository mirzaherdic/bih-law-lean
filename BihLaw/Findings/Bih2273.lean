import BihLaw.Defeasible

/-!
# BIH-2273: dismissal of the municipal mayor in Kanton 10: by two thirds of the councillors (Zakon o lokalnoj samoupravi čl. 21 st. 5) vs only by the vote of the citizens (FBiH law 19/08 čl. 6 st. 4)

Formalized in MH-1699.

Modelling choices.
* Situation: a mayor in office, elected by the voters, and a vote of the council on removing them. Conduct: whether the mayor is out of office on that
  vote. The mayor cannot be both.
* **'Smjena' and 'opoziv'.** The cantonal sentence needs that two thirds of the councillors declare for the removal ('za njegovu smjenu izjasni'); it names no
  form. A vote of two thirds for the decision to start the recall (19/08 čl. 6 st. 3) is such a declaration. 19/08 governs the end of the
  term, the recall and the replacement of mayors (čl. 1) and knows only two ways in which the term ends early: the grounds of the Izborni
  zakon čl. 1.10 (čl. 5) and the citizens' vote (čl. 6 st. 4). Item 2 of čl. 1.10 ('ako je opozvan u skladu sa zakonom') leads back to čl. 6.
* 'Mandat načelnika prestaje ukoliko natpolovična većina građana koji su glasali donese odluku' is read as 'only if': the decision of the council
  opens a procedure in which the citizens decide ('građani odlučuju'), and their decision binds the council (st. 5).
* Čl. 5 is an exception to čl. 6: there the term ends without a vote. Čl. 11 (no recall for 100 days after the election and in the year
  of local elections) is an exception too; the witness lies outside both.
* The reading not taken: čl. 21 st. 5 speaks only of a mayor the council elected under čl. 21 st. 2. Since every mayor is elected by the
  voters, it would then have no case and nothing would collide (`no_collision_if_only_council_elected`). The paragraph says 'općinski načelnik' without such a
  limit.
* Čl. 58 st. 4 of 49/06 did not end the sentence: 49/06 does not say how a mayor is dismissed.
* A federal and a cantonal law: neither the later nor the special one prevails.
-/

namespace BihLaw.Findings.Bih2273

open BihLaw

/-- A mayor of a municipality in the canton and a vote of the council on their removal. -/
structure Case where
  /-- all members of the council -/
  councillors : Nat
  /-- the councillors who declared for the removal -/
  forRemoval : Nat
  /-- the mayor was elected directly by the voters -/
  electedByVoters : Bool
  /-- the council adopted the decision that accepts the initiative for the recall (19/08 čl. 6 st. 3) -/
  recallAccepted : Bool
  /-- a ground of the Izborni zakon čl. 1.10 other than the recall ended the term (19/08 čl. 5) -/
  otherGround : Bool
  /-- fewer than 100 days since the mayor's election, or the year of local elections (19/08 čl. 11) -/
  recallBarred : Bool
  /-- the citizens who have voted on the recall -/
  citizensVoted : Nat
  /-- those of them who voted for it -/
  citizensFor : Nat
  deriving Repr

/-- Whether the mayor is out of office or still holds it. -/
inductive Office where
  | dismissed
  | inOffice
  deriving Repr, DecidableEq

def mayors (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law,
    act := "Zakon o izboru, prestanku mandata, opozivu i zamjeni načelnika općina u Federaciji Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 19/08", article }

/-- 19/08 čl. 6 st. 4: "Ako općinsko vijeće donese odluku o prihvaćanju inicijative opoziva načelnika, provodi se postupak u kojem građani odlučuju
direktnim tajnim glasanjem. Mandat načelnika prestaje ukoliko natpolovična većina građana koji su glasali donese odluku o opozivu načelnika."
Conditions: a mayor within the act, elected by the voters (čl. 4 st. 1), and the council's decision. Exceptions: čl. 5 ("Izabranom načelniku prestaje
mandat prije isteka vremena na koje je izabran u skladu sa odredbom člana 1.10. Izbornog zakona") and čl. 11 ("Postupak opoziva načelnika ne može
se voditi 100 dana nakon izbora načelnika, niti u izbornoj godini predviđenoj za lokalne izbore"). In force on 17. 4. 2008 (čl. 13). -/
def mayorsLaw : Norm Case Office :=
  { source := mayors "čl. 6 st. 4"
    enacted := 20080417
    scope := fun c => c.electedByVoters = true ∧ c.recallAccepted = true
    exceptions := [⟨mayors "čl. 5", fun c => c.otherGround = true⟩, ⟨mayors "čl. 11", fun c => c.recallBarred = true⟩]
    deontic := .duty fun c o => o = .dismissed ↔ c.citizensVoted < 2 * c.citizensFor }

/-- Cantonal čl. 21 st. 5, second sentence: "Općinski načeinik bit će smjenjen sa dužnosti ako se za njegovu smjenu izjasni dvije trećine općinskih
vijećnika." In force on 4. 4. 1998 (čl. 50). -/
def cantonLaw : Norm Case Office :=
  { source := { jurisdiction := .canton "10", rank := .law, act := "Zakon o lokalnoj samoupravi",
                gazette := "Narodne novine Hercegbosanske županije 4/98, 13/00, 10/05", article := "čl. 21 st. 5" }
    enacted := 19980404
    scope := fun c => 2 * c.councillors ≤ 3 * c.forRemoval
    deontic := .duty fun _ o => o = .dismissed }

/-- Wherever two thirds of the council accept the recall and the citizens have not (or not yet) voted for it, the two laws collide. -/
theorem collide {c : Case} (hv : c.electedByVoters = true) (ha : c.recallAccepted = true) (ho : c.otherGround = false)
    (hb : c.recallBarred = false) (h23 : 2 * c.councillors ≤ 3 * c.forRemoval) (hc : ¬ c.citizensVoted < 2 * c.citizensFor) :
    Collide mayorsLaw cantonLaw c := by
  refine ⟨⟨⟨hv, ha⟩, ?_⟩, Norm.applies_of_no_exceptions rfl h23, fun _ h => hc (h.1.1 h.2)⟩
  intro e he
  simp only [mayorsLaw, List.mem_cons, List.not_mem_nil, or_false] at he
  rcases he with rfl | rfl
  · simp [ho]
  · simp [hb]

/-- A council of 15; ten vote for the removal; the citizens have not voted yet. -/
def witness : Case :=
  { councillors := 15, forRemoval := 10, electedByVoters := true, recallAccepted := true, otherGround := false, recallBarred := false,
    citizensVoted := 0, citizensFor := 0 }

/-- The witness in words: in the second year of the term, ten of a council's 15 members vote to remove the mayor and the council accepts the
initiative for the recall. Under the cantonal law the mayor is dismissed by that vote; under 19/08 the mayor stays in office until the
citizens have voted, and leaves it only if most of those voting are for the recall. -/
theorem conflict : GenuineConflict mayorsLaw cantonLaw :=
  ⟨witness, collide rfl rfl rfl rfl (by decide) (by decide),
    unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) (fun h => h) (fun h => h)⟩

/-- Once the citizens have voted for the recall both laws have the mayor out of office. -/
theorem no_collision_after_recall {c : Case} (h : c.citizensVoted < 2 * c.citizensFor) : ¬ Collide mayorsLaw cantonLaw c :=
  fun hc => hc.2.2 .dismissed ⟨⟨fun _ => h, fun _ => rfl⟩, rfl⟩

/-- The reading not taken: only a mayor elected by the council can be dismissed by it. -/
def cantonLawOwnMayor : Norm Case Office :=
  { cantonLaw with scope := fun c => 2 * c.councillors ≤ 3 * c.forRemoval ∧ c.electedByVoters = false }

theorem no_collision_if_only_council_elected (c : Case) : ¬ Collide mayorsLaw cantonLawOwnMayor c :=
  fun hc => Bool.noConfusion (hc.1.1.1.symm.trans hc.2.1.1.2)

end BihLaw.Findings.Bih2273
