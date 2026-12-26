import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-3154, cross-check (MH-2403)

Second formalization, written without reading `BihLaw.Findings.Bih3154` or the finding's explanation
(`docs/method/cross-check.md`), from the claim in MH-2403 and the texts in `corpus/rs/`: the evidence rulebook 86/14 ("the
rulebook"), the Закон о општем управном поступку ("ZUP"), the Zakon o državljanstvu Republike Srpske 59/14 and the Zakon o
poreskom postupku Republike Srpske 78/20, 37/22.

**Whose proof.** Settled taxes are a condition of citizenship law čl. 11 st. 1 tač. i, which čl. 13 and čl. 28 st. 1 take over. A spouse
(čl. 12) has no such condition; čl. 16 st. 1 and 2 free stateless persons, refugees and their children from it.

**The ZUP governs the procedure.** The Ministry of Administration and Local Self-Government decides (čl. 31 st. 1), a 'републички орган
управе' (ZUP čl. 1 st. 1).

**The fact is on an official record.** The Tax Administration keeps the 'Jedinstvena evidencija o prijavljenim i uplaćenim porezima'
(tax procedure law čl. 16 st. 1) and calls it 'službena evidencija' (čl. 17 st. 1). Tax secrecy does not stop the Ministry: the
Administration 'dužna je dati podatke' to 'republičkim organima uprave' (čl. 4 st. 3 tač. 1). ZUP čl. 124 st. 3 does not say whose
record it is ('о којима се води службена евиденција'). Taxes abroad, and records outside Republika Srpska, are left out.

**No special law.** ZUP čl. 2 lets a question of procedure be regulated differently 'посебним законом', and čl. 3 gives way to a
procedure 'законом прописан'. The citizenship law lays down the condition, not who brings the proof; its čl. 11 st. 3 leaves the closer
rules on 'pribavljanje dokaza' to a 'podzakonski akt' and says nothing of a departure from the ZUP. If that empowerment were enough,
nothing would collide (`no_collision_if_delegation_is_special_law`).

**Who brings the proof.** ZUP čl. 124 st. 3 puts the task on the official. It is read with čl. 125 st. 2: 'Од странке се неће тражити да
поднесе доказе, које брже и лакше може прибавити орган'. So the two norms give one task to two different persons. The rulebook itself
divides the proofs so: čl. 2 'прибављају се по службеној дужности', čl. 5 'странац прибавља'. If both could be done side by side,
nothing would collide (`both_met_if_side_by_side`).
-/

namespace BihLaw.Findings.Bih3154CrossCheck

open BihLaw

/-- The way to citizenship of Republika Srpska by naturalisation. -/
inductive Route where
  /-- čl. 11 -/
  | general
  /-- čl. 12: no condition on taxes -/
  | spouse
  /-- čl. 13: with the conditions of čl. 11 -/
  | returnedEmigrant
  /-- čl. 16: freed from čl. 11 st. 1 tač. i -/
  | statelessOrRefugee
  /-- čl. 28 st. 1: with the conditions of čl. 11 except tač. a and b -/
  | reacquisition
  deriving DecidableEq, Repr

/-- The citizenship law asks for settled taxes on this route. -/
def Route.asksTaxes : Route → Bool
  | .general | .returnedEmigrant | .reacquisition => true
  | .spouse | .statelessOrRefugee => false

/-- Proof of one tax obligation in a request for citizenship before the Ministry. -/
structure Request where
  route : Route
  /-- the obligation is on the official record of a body of Republika Srpska -/
  onRecord : Bool
  /-- a special law regulates otherwise who brings the proof (ZUP čl. 2 and 3) -/
  specialLaw : Bool
  /-- the fact was established before and has probably changed since (ZUP čl. 154 st. 2, second sentence) -/
  changedSince : Bool
  deriving DecidableEq, Repr

/-- Who has to bring the proof into the file. -/
inductive Supplier where
  | party
  | body
  deriving DecidableEq, Repr

def rulebook (article : String) : Source :=
  { jurisdiction := .rs, rank := .bylaw
    act := "Правилник о начину прибављања доказа у поступку за стицање држављанства Републике Српске прирођењем и олакшаним прирођењем"
    gazette := "Službeni glasnik Republike Srpske 86/14", article }

def zup (article : String) : Source :=
  { jurisdiction := .rs, rank := .law
    act := "Закон о општем управном поступку"
    gazette := "Službeni glasnik Republike Srpske 13/02, 87/07 (ispravka), 50/10, 66/18", article }

/-- Rulebook čl. 5: "Доказ о измирењу свих пореских и других финансијских обавеза странац прибавља од надлежног пореског или другог
надлежног органа у земљи поријекла странца и у Босни и Херцеговини." -/
def foreignerObtains : Norm Request Supplier :=
  { source := rulebook "čl. 5"
    enacted := 20141007
    scope := fun r => r.route.asksTaxes = true
    deontic := .duty fun _ c => c = .party }

/-- ZUP čl. 2: "Поједина питања поступка … могу се посебним законом уредити друкчије него што су уређена овим законом". -/
def specialProcedure : Exception Request :=
  { source := zup "čl. 2", holds := fun r => r.specialLaw = true }

/-- ZUP čl. 154 st. 2: where a right is acquired and the facts have probably changed, the official "ће тражити да странка поднесе доказе …,
или ће их орган сам прибавити". Read generously as an exception. -/
def changedFacts : Exception Request :=
  { source := zup "čl. 154 st. 2", holds := fun r => r.changedSince = true }

/-- ZUP čl. 124 st. 3: "Службено лице прибавиће по службеној дужности податке о чињеницама о којима се води службена евиденција." -/
def officialObtains : Norm Request Supplier :=
  { source := zup "čl. 124 st. 3"
    scope := fun r => r.onRecord = true
    exceptions := [specialProcedure, changedFacts]
    deontic := .duty fun _ c => c = .body }

theorem conflict_at {r : Request} (ht : r.route.asksTaxes = true) (ho : r.onRecord = true)
    (hs : r.specialLaw = false) (hc : r.changedSince = false) :
    GenuineConflictAt foreignerObtains officialObtains r := by
  refine ⟨⟨Norm.applies_of_no_exceptions rfl ht,
    ⟨ho, by simp [officialObtains, specialProcedure, changedFacts, hs, hc]⟩, fun c h => ?_⟩,
    unsettled_of_rank_ne (by simp [foreignerObtains, officialObtains, rulebook, zup]) id id⟩
  exact Supplier.noConfusion (h.1.symm.trans h.2)

/-- A foreigner with permanent residence in Banja Luka applies under čl. 11; the income tax is on the Tax Administration's record. -/
def witness : Request :=
  { route := .general, onRecord := true, specialLaw := false, changedSince := false }

/-- **The conflict.** The rulebook sends the foreigner to the Tax Administration of Republika Srpska for proof that the taxes are paid;
the ZUP makes the Ministry's official obtain that fact ex officio from the Administration's record. -/
theorem conflict : GenuineConflict foreignerObtains officialObtains :=
  ⟨witness, conflict_at rfl rfl rfl rfl⟩

/-- The law is the one to apply. -/
theorem law_is_superior : PrevailsBy .superior officialObtains foreignerObtains :=
  ⟨Or.inl ⟨rfl, by decide⟩, id⟩

/-- Control: what is on no such record (taxes in the country of origin) is not for the official to obtain. -/
theorem no_collision_off_record {r : Request} (h : r.onRecord = false) :
    ¬ Collide foreignerObtains officialObtains r :=
  fun hc => Bool.noConfusion (h.symm.trans hc.2.1.1)

/-- Control: a spouse, a stateless person or a refugee need not prove settled taxes. -/
theorem no_collision_without_condition {r : Request} (h : r.route.asksTaxes = false) :
    ¬ Collide foreignerObtains officialObtains r :=
  fun hc => Bool.noConfusion (h.symm.trans hc.1.1)

/-- The reading not taken: if citizenship law čl. 11 st. 3 made the rulebook's division that of a special law, nothing would collide. -/
theorem no_collision_if_delegation_is_special_law {r : Request} (h : r.specialLaw = true) :
    ¬ Collide foreignerObtains officialObtains r :=
  not_collide_of_defeated_right ⟨specialProcedure, by simp [officialObtains], h⟩

/-- The other reading not taken: if the foreigner may be asked although the official obtains the data, both can be done
(first component: the foreigner brings the proof; second: the official obtains the data). -/
theorem both_met_if_side_by_side : ∃ c : Bool × Bool, c.1 = true ∧ c.2 = true :=
  ⟨(true, true), rfl, rfl⟩

end BihLaw.Findings.Bih3154CrossCheck
