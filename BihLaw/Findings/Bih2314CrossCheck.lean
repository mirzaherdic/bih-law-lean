import BihLaw.Defeasible

/-!
# BIH-2314, cross-check (MH-2151)

Second formalization, written without reading `BihLaw.Findings.Bih2314` or the finding's explanation
(`docs/method/cross-check.md`), from the claim in MH-2151 and the text in `corpus/`.

**The canton's fee law** (Zakon o upravnim pristojbama ŽZH). Čl. 15 st. 2: "Ako podnesak za koji nije plaćena pristojba ili
nije plaćena u dostatnom iznosu stigne poštom, tijelo će pozvati pristojbenog obveznika pismenom opomenom da u roku od pet
dana od dana prijema pismene opomene plati redovnu pristojbu i pristojbu na opomenu." St. 4: "Tijelo može pokrenuti postupak i
po podnescima … za koje pristojba nije plaćena … u slučaju iz stavka (2) ovog članka, ali rješenje ili drugi akt ne može biti
uručen stranci prije nego što bude plaćena redovna pristojba i pristojba po opomeni." Čl. 20 st. 2 fines the responsible
person who serves it earlier. Čl. 1: cantonal bodies and persons given public powers by a cantonal law; čl. 9, 10: exemptions.

**The federal law** (Zakon o upravnom postupku). Čl. 216 st. 2: "U ostalim slučajevima kad se postupak pokreće povodom zahtjeva
stranke, … nadležni organ je dužan donijeti rješenje i dostaviti ga stranci najkasnije u roku od 60 dana, ako posebnim
propisom nije određen kraći rok." The 'other cases' are those st. 1 (30 days) leaves out: a special investigation is needed or
the decision cannot be made without delay. St. 4: 15 days in the shortened procedure of čl. 139. Čl. 142 and 143: the procedure
may or must be stayed for a preliminary question. Čl. 298 st. 1 tač. 9 and st. 2 fine the responsible person who misses the
time limit.

**When the 60 days run.** St. 1 counts from "dana predaje urednog zahtjeva"; st. 2 names no start. Even with 'uredan' read into
st. 2, the missing fee does not make the request irregular: a defect under čl. 67 st. 1 is one 'koji sprečava postupanje po
podnesku', and čl. 15 st. 4 of the fee law itself lets the body proceed without the fee. No provision of either law says that
the unpaid request is deemed not made or that the time limit rests; the fee is collected by force (fee law čl. 16).
`requestOrderly` holds the other requirements of čl. 67.

**Priority clauses.** 'Ako posebnim propisom nije određen kraći rok' gives way to shorter limits only, and čl. 15 st. 4 sets
none. Čl. 1 st. 2: a canton's supplementary rules 'moraju biti sukladna ovom zakonu'; čl. 2: only a special *federal* law may
depart. Neither law yields to the other here.
-/

namespace BihLaw.Findings.Bih2314CrossCheck

open BihLaw

/-- A request to a body in Zapadnohercegovački kanton. Days count from the day the orderly request is received. -/
structure Situation where
  /-- a cantonal administrative body, or a person given public powers by a cantonal law (fee law čl. 1; federal law čl. 1) -/
  cantonalBody : Bool
  /-- the body decides on it in an administrative matter and is competent (federal law čl. 1, 216) -/
  administrativeMatter : Bool
  /-- the procedure starts on the party's request -/
  onPartyRequest : Bool
  /-- the request meets the requirements of federal law čl. 67, the fee aside -/
  requestOrderly : Bool
  /-- no special investigation is needed and nothing else delays the decision (federal law čl. 216 st. 1) -/
  decidableWithoutDelay : Bool
  /-- a case of the shortened procedure (federal law čl. 139, 216 st. 4) -/
  shortenedProcedure : Bool
  /-- a special provision sets a time limit shorter than 60 days -/
  shorterSpecialLimit : Bool
  /-- the procedure is stayed for a preliminary question (federal law čl. 142, 143) -/
  stayed : Bool
  arrivedByPost : Bool
  /-- the party or the act is exempt from the fee (fee law čl. 9, 10) -/
  exempt : Bool
  /-- the regular fee was not paid, or not in full, when the request arrived -/
  unpaidOnArrival : Bool
  /-- the written reminder of čl. 15 st. 2 was served -/
  reminded : Bool
  /-- the day on which both the regular fee and the reminder fee are paid; `none` if they never are -/
  paidDay : Option Nat
  deriving DecidableEq, Repr

/-- What the body does: the day on which it serves the decision, `none` if it does not. -/
structure Conduct where
  servedDay : Option Nat
  deriving DecidableEq, Repr

/-- Fee law čl. 15 st. 4 with st. 2 and čl. 1, 9, 10: no service before both fees are paid. Not serving at all complies. -/
def feeLaw : Duty Situation Conduct where
  source :=
    { jurisdiction := .canton "Zapadnohercegovački", rank := .law
      act := "Zakon o upravnim pristojbama s Tarifom upravnih pristojbi Županije Zapadnohercegovačke"
      gazette := "Narodne novine Županije Zapadnohercegovačke 8/14, 25/19, 29/21, 23/25"
      article := "čl. 15 st. 4" }
  applies s := s.cantonalBody = true ∧ s.arrivedByPost = true ∧ s.exempt = false ∧ s.unpaidOnArrival = true ∧
    s.reminded = true
  compliant s c := ∀ d, c.servedDay = some d → ∃ p, s.paidDay = some p ∧ p ≤ d

def zup (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o upravnom postupku"
    gazette := "Službene novine Federacije BiH 2/98, 48/99, 61/22", article }

/-- Federal law čl. 216 st. 2: the decision is made and served by day 60, in the cases st. 1 leaves out and where no special
provision sets a shorter limit. Exceptions: the shortened procedure (st. 4) and a stay (čl. 142, 143). -/
def procedureLaw : Norm Situation Conduct where
  source := zup "čl. 216 st. 2"
  scope s := s.cantonalBody = true ∧ s.administrativeMatter = true ∧ s.onPartyRequest = true ∧
    s.requestOrderly = true ∧ s.decidableWithoutDelay = false ∧ s.shorterSpecialLimit = false
  exceptions :=
    [{ source := zup "čl. 216 st. 4", holds := fun s => s.shortenedProcedure = true },
     { source := zup "čl. 142 i 143", holds := fun s => s.stayed = true }]
  deontic := .duty fun _ c => ∃ d, c.servedDay = some d ∧ d ≤ 60

def witness : Situation :=
  { cantonalBody := true, administrativeMatter := true, onPartyRequest := true, requestOrderly := true
    decidableWithoutDelay := false, shortenedProcedure := false, shorterSpecialLimit := false, stayed := false
    arrivedByPost := true, exempt := false, unpaidOnArrival := true, reminded := true, paidDay := none }

/-- A party, not exempt, posts a ministry of the canton a request that needs a special investigation, without the fee. The
ministry reminds the party, who still does not pay. The federal law obliges the ministry to serve its decision by day 60; the
canton's law forbids it to serve any. Two legal orders, and no clause by which either yields. -/
theorem conflict : GenuineConflict feeLaw.toNorm procedureLaw := by
  refine ⟨witness, ⟨?_, ⟨?_, ?_⟩, ?_⟩, unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩
  · exact Norm.applies_of_no_exceptions rfl (by simp [Duty.toNorm, feeLaw, witness])
  · simp [procedureLaw, witness]
  · simp [procedureLaw, witness]
  · intro c ⟨ha, d, hd, _⟩
    obtain ⟨p, hp, _⟩ := ha d hd
    simp [witness] at hp

/-- Not only the party who never pays: every payment after day 60 makes the two irreconcilable. -/
theorem clash_of_late_payment (s : Situation) (p : Nat) (hp : s.paidDay = some p) (hlate : 60 < p) :
    Deontic.Clash feeLaw.toNorm.deontic procedureLaw.deontic s := by
  intro c ⟨ha, d, hd, hle⟩
  obtain ⟨q, hq, hqd⟩ := ha d hd
  rw [hp] at hq
  cases hq
  omega

/-- Control: when both fees are paid by day 60, serving on that day honours both. -/
theorem no_clash_of_timely_payment (s : Situation) (p : Nat) (hp : s.paidDay = some p) (h : p ≤ 60) :
    ¬ Deontic.Clash feeLaw.toNorm.deontic procedureLaw.deontic s := by
  intro hc
  refine hc { servedDay := some p } ⟨?_, p, rfl, h⟩
  intro d hd
  cases hd
  exact ⟨p, hp, Nat.le_refl _⟩

end BihLaw.Findings.Bih2314CrossCheck
