import BihLaw.Defeasible

/-!
# BIH-4012: begun proceedings finished under the amended Una-Sana law on officials' property, with a heavier fine (čl. 28 st. 1, čl. 22a st. 1 tač. e), vs no penalty heavier than at the time (European Convention čl. 7 st. 1; FBiH Zakon o prekršajima čl. 4)

Formalized in MH-3535. `conflict` is against the Convention, `conflict_misdemeanour_law` against the FBiH misdemeanour law.

**The cantonal law** (17/22, 10/23, 20/24). Law 20/24 entered into force on 3 August 2024. It wrote:
* čl. 28 ('Primjena Zakona na pokrenute postupke') st. 1: 'Započeti postupci dovršit će se prema odredbama ovog Zakona.'
* čl. 22a st. 1 ('Nosilac javne funkcije, odnosno rukovodeći državni službenik kaznit će se'): tač. a, 500 to 1.000 KM for 'neopravdano kašnjenje u godišnjem prijavljivanju imovine (član 10.)'; tač. e, 3.000 to 5.000 KM 'za
  nepodnošenje godišnje prijave imovine (član 10)'.
* čl. 4 tač. o and p: delay is delivery 'u periodu do tri mjeseca od isteka roka'; 'neprijavljivanje' is no delivery at all, or delivery 'u periodu dužem od tri mjeseca od isteka roka'.
* čl. 10: the yearly declaration is made 'od 1. do 31. marta' for the past year.

**The fine at the time.** In the version 17/22 the yearly declaration was due 'od 1. do 31. januara' (čl. 10), and čl. 22a st. 1 tač. a had 1.000 to 2.500 KM 'za kašnjenje u godišnjem prijavljivanju imovine (član 10.)', without a
limit in time. Nothing else there fined a yearly declaration delivered late.

**The two days.** The amended law moved the last day from 31 January to 31 March. Its three months are counted here from the later day, which is the better one for the official: a declaration delivered in the middle of June 2024 is then
still a delay, and 1.000 KM meets both laws (`no_collision_mid_june`). The witness delivered in the middle of July.

**Exceptions in the model.** Čl. 28 st. 3 (no form delivered by 3 August 2024: the fine of tač. a) and čl. 11b (persons who owe no yearly declaration).

**The misdemeanour law** (63/14, 19/25). Čl. 19 allows a fine below the minimum in mitigating circumstances, not below the least fine (30 KM, čl. 22 st. 4); čl. 27 a reprimand only where the highest fine is 3.000 KM. A conditional
sentence (čl. 25) also fixes a fine. Čl. 4: 'Niko ne može biti kažnjen za prekršaj … ako radnja … prije nego što je bila izvršena nije bila zakonom … određena kao prekršaj i za koju zakonom … nije propisana vrsta i visina sankcije'.

**The Convention**, čl. 7 st. 1: 'izrečena kazna neće biti teža od one koja se primjenjivala u vrijeme izvršenja krivičnog djela.' The printed words are enough here; the rule on the milder later law is not used. Whether this
misdemeanour is a 'krivično djelo' in the sense of the Convention is an open term: the rule punishes and deters, but speaks to office-holders, not to everyone.
-/

namespace BihLaw.Findings.Bih4012

/-- A range of fines in KM, both ends included. -/
structure Range where
  lo : Nat
  hi : Nat
  deriving Repr, DecidableEq

/-- A yearly declaration of an office-holder or a managing civil servant that was not delivered in time without a justification. Misdemeanour proceedings were begun; guilt is established and limitation has not run. Days are `YYYYMMDD`. -/
structure Case where
  /-- the calendar year in which the declaration was due -/
  year : Nat
  /-- the day it was delivered; `none`: never -/
  delivered : Option Nat
  /-- the day the proceedings were begun -/
  begun : Nat
  /-- the day of the decision -/
  decided : Nat
  /-- čl. 11b: the person owed no yearly declaration -/
  exempt : Bool
  /-- the conditions of čl. 19 of the misdemeanour law are met -/
  mitigating : Bool
  /-- the conditions of čl. 27 of the misdemeanour law are met, the limit on the fine aside -/
  evidentlyLight : Bool
  deriving Repr, DecidableEq

/-- Conduct: how the case is decided. -/
inductive Sanction where
  /-- a fine in KM, also one fixed in a conditional sentence -/
  | fine (km : Nat)
  | reprimand
  | nothing
  deriving Repr, DecidableEq

/-- Law 20/24 entered into force: the eighth day after 26 July 2024 (its čl. 16). -/
def newLaw : Nat := 20240803

/-- Last day under čl. 10 of 17/22. -/
def oldDeadline (s : Case) : Nat := s.year * 10000 + 131

/-- Last day under čl. 10 as amended. -/
def newDeadline (s : Case) : Nat := s.year * 10000 + 331

/-- Three months from the last day under čl. 10 as amended (čl. 4 tač. o, p). -/
def threeMonths (s : Case) : Nat := s.year * 10000 + 630

/-- The fine in force when the declaration was delivered late, before law 20/24 (17/22 čl. 22a st. 1 tač. a). `none`: no fine for it. -/
def oldFine (s : Case) : Option Range :=
  match s.delivered with
  | none => none
  | some d => if oldDeadline s < d ∧ d < newLaw then some ⟨1000, 2500⟩ else none

/-- The fine under the amended law (čl. 22a st. 1 tač. a and e, with čl. 4 tač. o and p). -/
def newFine (s : Case) : Option Range :=
  match s.delivered with
  | none => some ⟨3000, 5000⟩
  | some d =>
    if threeMonths s < d then some ⟨3000, 5000⟩
    else if newDeadline s < d then some ⟨500, 1000⟩
    else none

/-- The sanction is one that a range gives, with čl. 19, 22 st. 4 and 27 of the misdemeanour law. -/
def Range.allows (r : Range) (s : Case) : Sanction → Prop
  | .fine k => k ≤ r.hi ∧ (r.lo ≤ k ∨ (s.mitigating = true ∧ 30 ≤ k))
  | .reprimand => r.hi ≤ 3000 ∧ s.evidentlyLight = true
  | .nothing => False

def cantonSource (article : String) : Source :=
  { jurisdiction := .canton "Unsko-sanski", rank := .law,
    act := "Zakon o prijavljivanju i postupku provjere podataka o imovini nosioca javnih funkcija u Unsko-sanskom kantonu",
    gazette := "Službeni glasnik Unsko-sanskog kantona 17/22 – prečišćeni tekst, 10/23, 20/24", article }

def zpSource : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o prekršajima",
    gazette := "Službene novine Federacije BiH 63/14, 19/25", article := "čl. 4" }

def conventionSource : Source :=
  { jurisdiction := .state, rank := .law, act := "Konvencija za zaštitu ljudskih prava i osnovnih sloboda",
    gazette := "Službeni glasnik BiH 6/99 (text read: Council of Europe, Bosnian translation)", article := "čl. 7 st. 1" }

/-- Čl. 28 st. 1 with čl. 22a st. 1, quoted above. Conditions: the proceedings were begun before law 20/24 and are decided under it, and the amended law fines the act. Exceptions: čl. 28 st. 3 ('do dana stupanja na snagu ovog
Zakona nisu dostavili popunjen obrazac prijave'), čl. 11b. Compliant: a sanction of the amended law. -/
def begunProceedings : Norm Case Sanction :=
  { source := cantonSource "čl. 28 st. 1, čl. 22a st. 1 tač. a, e"
    enacted := newLaw
    scope := fun s => s.begun < newLaw ∧ newLaw ≤ s.decided ∧ (newFine s).isSome = true
    exceptions := [
      { source := cantonSource "čl. 28 st. 3", holds := fun s => ∀ d, s.delivered = some d → newLaw ≤ d },
      { source := cantonSource "čl. 11b", holds := fun s => s.exempt = true }]
    deontic := .duty fun s c => ∀ r, newFine s = some r → r.allows s c }

/-- Whether the misdemeanour is a 'krivično djelo' in the sense of čl. 7 of the Convention. -/
def krivicnoDjelo : OpenTerm Case :=
  { term := "krivičnog djela", source := conventionSource
    decidedBy := "the court deciding on the misdemeanour, in the last instance the Constitutional Court of BiH and the European Court of Human Rights"
    why := "the Convention does not define it; the European Court looks at the name in domestic law, the nature of the offence and the severity of the penalty, and this rule binds only office-holders and managing civil servants" }

/-- Convention čl. 7 st. 1, second sentence, quoted above. Conditions: the act is a 'krivično djelo' and a penalty applied to it at the time. Compliant: no penalty heavier than the heaviest then laid down.
Priority: Ustav BiH čl. II st. 2, 'Ovi akti imaju prioritet nad svim ostalim zakonima.' -/
def convention : Norm Case Sanction :=
  { source := conventionSource
    scope := fun s => krivicnoDjelo.Holds s ∧ (oldFine s).isSome = true
    outranks := fun src => src.rank ≠ .constitution
    deontic := .duty fun s c => ∀ r k, oldFine s = some r → c = .fine k → k ≤ r.hi }

/-- How čl. 4 of the misdemeanour law is read. -/
inductive Reading where
  /-- the sanction imposed must be of the kind and amount laid down before the act -/
  | thatAmount
  /-- it is enough that some kind and amount was laid down before the act -/
  | someAmount
  deriving Repr, DecidableEq

/-- Zakon o prekršajima čl. 4, quoted above. It covers every misdemeanour case. -/
def misdemeanourLaw (r : Reading) : Norm Case Sanction :=
  { source := zpSource
    enacted := 20140814
    scope := fun _ => True
    deontic := .duty fun s c => c = .nothing ∨ match r with
      | .thatAmount => ∃ o, oldFine s = some o ∧ o.allows s c
      | .someAmount => (oldFine s).isSome = true }

/-- The declaration due by 31 January 2024 was delivered on 15 July 2024; proceedings were begun on 22 July 2024 and are decided on 1 October 2024. No mitigating circumstances. -/
def witness : Case :=
  { year := 2024, delivered := some 20240715, begun := 20240722, decided := 20241001, exempt := false, mitigating := false, evidentlyLight := false }

theorem witness_new : newFine witness = some ⟨3000, 5000⟩ := by decide
theorem witness_old : oldFine witness = some ⟨1000, 2500⟩ := by decide

theorem begun_applies : begunProceedings.applies witness := by
  refine ⟨⟨by decide, by decide, by decide⟩, ?_⟩
  intro e he
  rcases List.mem_cons.1 he with rfl | he
  · intro h
    exact absurd (h 20240715 rfl) (by decide)
  · cases List.mem_singleton.1 he
    intro h
    exact Bool.noConfusion h

/-- An office-holder delivered the yearly declaration on 15 July 2024, more than three months late by either last day, and proceedings were begun before law 20/24. Čl. 28 st. 1 has them finished under the amended law: at least 3.000 KM.
When the declaration was delivered the fine was at most 2.500 KM, and the Convention allows none heavier. No decision meets both. Two legal orders, neither yields. It rests on the misdemeanour being a 'krivično djelo' in the
sense of the Convention. -/
theorem conflict (h : Determined [krivicnoDjelo] witness) : GenuineConflict begunProceedings convention := by
  refine ⟨witness, ⟨begun_applies, Norm.applies_of_no_exceptions rfl ⟨h _ (List.mem_singleton.2 rfl), by decide⟩, ?_⟩,
    unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) (fun h => h) (fun h => h)⟩
  intro c ⟨h1, h2⟩
  have a := h1 _ witness_new
  cases c with
  | nothing => exact a
  | reprimand => exact absurd a.1 (by decide)
  | fine k =>
    have b : k ≤ 2500 := h2 _ k witness_old rfl
    rcases a.2 with a | a
    · have a : 3000 ≤ k := a
      omega
    · exact Bool.noConfusion a.1

/-- The same witness against čl. 4 of the misdemeanour law, read as asking for the amount laid down before the act. No open term. -/
theorem conflict_misdemeanour_law : GenuineConflict begunProceedings (misdemeanourLaw .thatAmount) := by
  refine ⟨witness, ⟨begun_applies, Norm.applies_of_no_exceptions rfl trivial, ?_⟩,
    unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) (fun h => h) (fun h => h)⟩
  intro c ⟨h1, h2⟩
  have a := h1 _ witness_new
  rcases h2 with rfl | ⟨o, ho, hb⟩
  · exact a
  · cases witness_old.symm.trans ho
    cases c with
    | nothing => exact a
    | reprimand => exact absurd a.1 (by decide)
    | fine k =>
      have b : k ≤ 2500 := hb.1
      rcases a.2 with a | a
      · have a : 3000 ≤ k := a
        omega
      · exact Bool.noConfusion a.1

/-- The Convention is the norm to apply. That does not cure čl. 28. -/
theorem convention_superior : PrevailsBy .superior convention begunProceedings :=
  ⟨Or.inr (Or.inr fun h => Rank.noConfusion h), fun h => h⟩

/-! ## Controls -/

/-- On the other reading of čl. 4 a fine of 3.000 KM meets both. -/
theorem no_collision_some_amount : ¬ Collide begunProceedings (misdemeanourLaw .someAmount) witness := by
  intro h
  refine h.2.2 (.fine 3000) ⟨?_, Or.inr (by decide)⟩
  intro r hr
  cases witness_new.symm.trans hr
  exact ⟨by decide, Or.inl (by decide)⟩

/-- With the mitigation of čl. 19 a fine of 2.000 KM meets both. -/
theorem no_collision_mitigating : ¬ Collide begunProceedings convention { witness with mitigating := true } := by
  intro h
  refine h.2.2 (.fine 2000) ⟨?_, ?_⟩
  · intro r hr
    have e : newFine { witness with mitigating := true } = some ⟨3000, 5000⟩ := by decide
    cases e.symm.trans hr
    exact ⟨by decide, Or.inr ⟨rfl, by decide⟩⟩
  · intro r k hr hk
    have e : oldFine { witness with mitigating := true } = some ⟨1000, 2500⟩ := by decide
    cases e.symm.trans hr
    cases hk
    decide

/-- Delivered in the middle of June 2024: within three months of 31 March, so only a delay, and 1.000 KM meets both. -/
theorem no_collision_mid_june : ¬ Collide begunProceedings convention { witness with delivered := some 20240614 } := by
  intro h
  refine h.2.2 (.fine 1000) ⟨?_, ?_⟩
  · intro r hr
    have e : newFine { witness with delivered := some 20240614 } = some ⟨500, 1000⟩ := by decide
    cases e.symm.trans hr
    exact ⟨by decide, Or.inl (by decide)⟩
  · intro r k hr hk
    have e : oldFine { witness with delivered := some 20240614 } = some ⟨1000, 2500⟩ := by decide
    cases e.symm.trans hr
    cases hk
    decide

/-- Who never delivered gets the lower fine of čl. 28 st. 3: the rule on begun proceedings with tač. e does not govern. -/
theorem no_collision_never_delivered (s : Case) (h : s.delivered = none) : ¬ Collide begunProceedings convention s :=
  fun hc => hc.1.2 _ (List.mem_cons_self ..) (fun _ hd => Option.noConfusion (h.symm.trans hd))

/-- Čl. 28 st. 1 if 'započeti postupci' meant only the Office's receipt and checking of declarations: no misdemeanour case is in its scope. -/
def onlyOfficeProcedures : Norm Case Sanction :=
  { begunProceedings with scope := fun _ => False }

theorem no_collision_if_only_office_procedures (s : Case) : ¬ Collide onlyOfficeProcedures convention s :=
  fun h => h.1.1

end BihLaw.Findings.Bih4012
