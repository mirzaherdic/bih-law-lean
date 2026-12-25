import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-1586 (rejected): the fine for the responsible person of an extra-budgetary user in Zapadnohercegovački kanton that borrows without the prior consent: 5.000–20.000 KM (canton's budget law čl. 101 tač. d) vs 1.500–3.000 KM (FBiH debt law čl. 89 st. 2)

Formalized in MH-1109; rejected in the cross-check, MH-1447 (`not_genuine`). "ZP": Zakon o proračunima u Županiji Zapadnohercegovačkoj (Narodne novine ŽZH 30/20, 41/23, 12/25, 8/26; the amendments
applied in `corpus/`). Debt law: Zakon o dugu, zaduživanju i garancijama u Federaciji Bosne i Hercegovine (Službene novine Federacije BiH 45/25).

* ZP čl. 101: 'Novčanom kaznom u iznosu od 5.000 KM do 20.000 KM bit će kažnjena za prekršaj odgovorna osoba proračunskog korisnika, odgovorna
  osoba izvanproračunskog fonda, nositelj izvršne vlasti Županije, grada ili općine, mjerodavan za proračun ili druga odgovorna osoba, ako: …
  d) postupak zaduženja provedu suprotno članku 65.- 68. ovoga Zakona;'
* ZP čl. 65 st. 2: 'Izvanproračunski korisnici mogu se zadužiti pod uvjetima propisanim odredbama Zakona kojim se regulira dug, zaduživanje i
  jamstva u Federaciji Bosne i Hercegovine, u skladu s propisima koji uređuju njihovo poslovanje.'
* Debt law čl. 16 st. 1: 'bez prethodne pisane saglasnosti ministarstva finansija kantona ne mogu se zaduživati: a) kantonalni i vanbudžetski
  korisnici'. Čl. 89 st. 1: an extra-budgetary user is fined 'ako zaključi ugovor o kreditu, zajmu i finansijskom lizingu bez prethodne pisane
  saglasnosti … ministarstva finansija kantona …'; st. 2: 'Za prekršaj iz stava (1) ovog člana novčanom kaznom u iznosu od 1.500 KM do 3.000 KM
  kaznit će se i odgovorno lice vanbudžetskog korisnika, …'.
* Both laws define the extra-budgetary user alike: a company, organisation, institution or other legal person under the decisive influence of
  the canton (or a city or municipality), in the general government sector and not a budget user (ZP čl. 2 tač. o; debt law čl. 2 item 43).

Modelling choices.
* Conduct: the fine imposed on the responsible person for the borrowing, in KM.
* The prior consent is a condition of borrowing under the debt law, so a loan without it is a loan contrary to ZP čl. 65 st. 2.
* **'Druga odgovorna osoba'** covers the responsible person of an extra-budgetary user. Čl. 101 names expressly only those of budget users
  and extra-budgetary funds, but its tač. d fines breaches of čl. 65 to 68, and čl. 65 st. 2 and 66 st. 2 bind extra-budgetary users. On the
  narrow reading, not taken, čl. 101 leaves them out and nothing collides (`apart_if_not_covered`).
* **'Postupak zaduženja'** is the making of the loan, consent included; read as the procedure of the canton, cities and municipalities only,
  it would come to the same as the narrow reading.
* **Two offences** (corrected in MH-1447). MH-1109 took the two items to describe one offence, since the breach of ZP čl. 65 st. 2 consists in
  nothing but the breach of the debt law; on that premise the ranges collide (`conflict_if_one_offence`). FBiH Zakon o prekršajima (63/14,
  19/25) čl. 12 st. 3 lets each body prescribe fines 'samo za povrede propisa koje oni donose', so the canton's fine punishes the breach of
  its own čl. 65 and the federal one the breach of the debt law. Čl. 24 has a fine set for each and a single one imposed from them: each range
  bounds its own fine and nothing collides (`not_genuine`; `docs/method/conflicts.md`, "Two fine ranges for one act"; BIH-0709, BIH-0887).
* **Mitigation.** Čl. 19 of the Zakon o prekršajima lets a fine go below the prescribed minimum where the offence had no serious consequences and
  there are mitigating circumstances. Then the floor of ZP falls away and 3.000 KM honours both (`meet_if_mitigated`). The witness has none.

**Priority.** Two legal orders. ZP čl. 65 st. 2 sends to the debt law for the conditions of borrowing, not for the fine, so čl. 101 does not
yield. ZP čl. 102 claims priority over other laws, but a cantonal clause cannot displace a federal law; it is written as `overrides`, which
has effect only within one order.
-/

namespace BihLaw.Findings.Bih1586

/-- Whose responsible person it is. -/
inductive Body where
  | budgetUser
  | extraBudgetaryFund
  /-- ZP čl. 2 tač. o; debt law čl. 2 item 43. -/
  | extraBudgetaryUser
  /-- A private company without a guaranteed debt: outside both provisions. -/
  | unrelated
  deriving DecidableEq, Repr

/-- A loan contract before the misdemeanour court. -/
structure Case where
  body : Body
  /-- A contract on a credit, a loan or financial leasing was concluded. -/
  contract : Bool
  /-- The canton's Ministry of Finance gave its prior written consent. -/
  consent : Bool
  /-- No serious consequences, and mitigating circumstances (Zakon o prekršajima čl. 19). -/
  mitigated : Bool
  deriving Repr

/-- The fine imposed on the responsible person for the borrowing, in KM. -/
abbrev FineKM := Nat

/-- ZP čl. 101 tač. d with čl. 65 st. 2 (quoted above). Conditions: the responsible person of a budget user, a fund or, as 'druga odgovorna
osoba', an extra-budgetary user; borrowing without the consent the debt law asks for. Compliant: a fine from 5.000 to 20.000 KM, the floor
falling away under Zakon o prekršajima čl. 19. -/
def cantonalFine : Norm Case FineKM :=
  { source :=
      { jurisdiction := .canton "Zapadnohercegovački", rank := .law, act := "Zakon o proračunima u Županiji Zapadnohercegovačkoj",
        gazette := "Narodne novine Županije Zapadnohercegovačke 30/20, 41/23, 12/25, 8/26", article := "čl. 101 tač. d" }
    enacted := 20201231
    scope := fun s => s.body ≠ .unrelated ∧ s.contract = true ∧ s.consent = false
    overrides := fun src => src.act ≠ "Zakon o proračunima u Županiji Zapadnohercegovačkoj"
    deontic := .duty fun s c => (s.mitigated = true ∨ 5000 ≤ c) ∧ c ≤ 20000 }

/-- Debt law čl. 89 st. 2 with st. 1 and čl. 16 st. 1 a (quoted above). Conditions: the responsible person of an extra-budgetary user; a contract
on a credit, a loan or financial leasing without the prior written consent of the canton's Ministry of Finance. (Public companies with losses
and legal persons with guaranteed debt are left out: no case here.) Compliant: a fine from 1.500 to 3.000 KM, the floor falling away
under čl. 19. -/
def federalFine : Norm Case FineKM :=
  { source :=
      { jurisdiction := .fbih, rank := .law, act := "Zakon o dugu, zaduživanju i garancijama u Federaciji Bosne i Hercegovine",
        gazette := "Službene novine Federacije BiH 45/25", article := "čl. 89 st. 2" }
    enacted := 20250626
    scope := fun s => s.body = .extraBudgetaryUser ∧ s.contract = true ∧ s.consent = false
    deontic := .duty fun s c => (s.mitigated = true ∨ 1500 ≤ c) ∧ c ≤ 3000 }

/-- Witness: the director of a company that is an extra-budgetary user of the canton signs a loan contract without the consent of the canton's
Ministry of Finance; nothing speaks for mitigation. -/
def witness : Case := { body := .extraBudgetaryUser, contract := true, consent := false, mitigated := false }

/-- On the premise of one offence, not the law's (header). For the director's loan without consent the canton's budget law prescribes at least 5.000 KM and the federal debt law at most 3.000 KM. No
amount is in both ranges; two legal orders, and neither norm yields. -/
theorem conflict_if_one_offence : GenuineConflict cantonalFine federalFine := by
  refine ⟨witness, ⟨Norm.applies_of_no_exceptions rfl ⟨?_, rfl, rfl⟩, Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl⟩, ?_⟩,
    unsettled_of_order_ne (fun e => Jurisdiction.noConfusion e) (fun e => e) (fun e => e)⟩
  · exact fun e => Body.noConfusion e
  · intro c ⟨⟨h1, _⟩, _, h2⟩
    cases h1 with
    | inl h => exact Bool.noConfusion h
    | inr h => exact absurd (Nat.le_trans h h2) (by decide)

/-- Where čl. 19 of the Zakon o prekršajima applies, a fine of 3.000 KM honours both. -/
theorem meet_if_mitigated (s : Case) (h : s.mitigated = true) : ¬ Collide cantonalFine federalFine s :=
  fun ⟨_, _, hc⟩ => hc 3000 ⟨⟨Or.inl h, by decide⟩, Or.inl h, by decide⟩

/-- The narrow reading, not taken: čl. 101 does not reach extra-budgetary users. -/
def cantonalFineNarrow : Norm Case FineKM :=
  { cantonalFine with
    scope := fun s => (s.body = .budgetUser ∨ s.body = .extraBudgetaryFund) ∧ s.contract = true ∧ s.consent = false }

theorem apart_if_not_covered (s : Case) : ¬ Collide cantonalFineNarrow federalFine s := by
  intro ⟨ha, hb, _⟩
  have hb : s.body = .extraBudgetaryUser := hb.1.1
  cases ha.1.1 with
  | inl h => exact Body.noConfusion (h.symm.trans hb)
  | inr h => exact Body.noConfusion (h.symm.trans hb)

/-- Control: with the consent neither provision governs. -/
theorem apart_with_consent (s : Case) (h : s.consent = true) : ¬ Collide cantonalFine federalFine s :=
  fun ⟨ha, _, _⟩ => Bool.noConfusion (h.symm.trans ha.1.2.2)

/-! ## Two offences, one fine for each -/

/-- The fines set for the two offences, in KM (Zakon o prekršajima čl. 24 st. 1). -/
structure Fines where
  /-- For the breach of ZP čl. 65 st. 2. -/
  cantonal : FineKM
  /-- For the breach of the debt law čl. 16 st. 1. -/
  federal : FineKM
  deriving Repr

/-- `cantonalFine` as a bound of the fine for the breach of the canton's law. -/
def cantonalOwn : Norm Case Fines :=
  { source := cantonalFine.source
    enacted := cantonalFine.enacted
    scope := cantonalFine.scope
    overrides := cantonalFine.overrides
    deontic := .duty fun s f => (s.mitigated = true ∨ 5000 ≤ f.cantonal) ∧ f.cantonal ≤ 20000 }

/-- `federalFine` as a bound of the fine for the breach of the debt law. -/
def federalOwn : Norm Case Fines :=
  { source := federalFine.source
    enacted := federalFine.enacted
    scope := federalFine.scope
    deontic := .duty fun s f => (s.mitigated = true ∨ 1500 ≤ f.federal) ∧ f.federal ≤ 3000 }

/-- The rejection: 5.000 KM for the one and 1.500 KM for the other honour both provisions in every case. -/
theorem not_genuine : ¬ GenuineConflict cantonalOwn federalOwn :=
  fun ⟨_, ⟨_, _, h⟩, _⟩ =>
    h ⟨5000, 1500⟩ ⟨⟨Or.inr (Nat.le_refl _), by decide⟩, Or.inr (Nat.le_refl _), by decide⟩

end BihLaw.Findings.Bih1586
