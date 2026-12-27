import BihLaw.Defeasible

/-!
# BIH-3695: Brčko Zakon o stečaju: 60 days for the representative body to file for bankruptcy (čl. 58 st. 6, 15), and a fine for not filing within 30 (čl. 295)

* Čl. 58 st. 5: where the debtor is a legal person, 'organ ovlašten za zastupanje dužan je da u slučaju nastupanja platežne nesposobnosti bez odgađanja podnese prijedlog'.
* Čl. 58 st. 6: 'Prijedlog za otvaranje stečajnog postupka mora se podnijeti u roku od 60 dana od dana nastupanja platežne nesposobnosti.'
* Čl. 58 st. 15: 'Ako stečajni dužnik, odnosno organ ovlašten za zastupanje stečajnog dužnika ne podnese prijedlog za otvaranje stečajnog postupka u roku od 60 dana od dana nastupanja platežne
  nesposobnosti, kaznit će se novčanom kaznom za prekršaj.'
* Čl. 295: 'Novčanom kaznom od 10.000 KM do 20.000 KM kaznit će se za prekršaj organ ovlašten za zastupanje stečajnog dužnika ako ne podnese prijedlog za otvaranje stečajnog postupka u roku od 30
  dana od dana nastupanja platežne nesposobnosti u skladu s članom 58 stavovima 2, 6, 15, 16 i 17 ovog zakona.'

Čl. 61 st. 2 and 63 st. 7 have it checked whether the filing came within 60 days. The original law (16/19) has the same 60 and 30 days, so no amendment caused the difference.

Formalized in MH-2446, once from the side of the body that files (`conflict`) and once from the side of whoever decides on the misdemeanour (`conflict_offence`).
-/

namespace BihLaw.Findings.Bih3695

open BihLaw

/-- An article of the Zakon o stečaju. -/
def law (article : String) : Source :=
  { jurisdiction := .brcko, rank := .law, act := "Zakon o stečaju"
    gazette := "Službeni glasnik Brčko distrikta BiH 18/25 (prečišćeni tekst: 16/19, 29/20, 16/22, 13/25)", article }

/-- Who must file. -/
structure Debtor where
  /-- insolvency has set in ('nastupanje platežne nesposobnosti', čl. 6 st. 3 and 5) -/
  insolvent : Bool
  /-- a legal person, for which the body authorised to represent it files (čl. 58 st. 5); otherwise an individual debtor (čl. 4 st. 2) -/
  throughBody : Bool
  deriving Repr

/-- A filing: the debtor, and the day of filing counted from the day insolvency set in. -/
structure Filing where
  debtor : Debtor
  day : Nat
  deriving Repr

/-- 'bez odgađanja' (čl. 58 st. 5): the 60 days are an outer limit; within them the body must not delay. -/
def withoutDelay : OpenTerm Filing :=
  { term := "bez odgađanja"
    source := law "čl. 58 st. 5"
    decidedBy := "the court that decides on the misdemeanour or on the liability of the body"
    why := "the law does not say how much time the preparation of the proposal and its documents (čl. 58 st. 4) may take" }

/-- The body files for an insolvent legal person. -/
def bodyMustFile (s : Debtor) : Prop := s.insolvent = true ∧ s.throughBody = true

/-- Čl. 58 st. 6 and 15 with st. 5 (quoted above), for the representative body, which st. 15 names on its own: a filing without delay and within 60 days is in time. The conduct is the day of filing. -/
def sixtyDays : Norm Debtor Nat :=
  { source := law "čl. 58 st. 5, 6, 15"
    scope := bodyMustFile
    deontic := .permission fun s day => day ≤ 60 ∧ withoutDelay.Holds ⟨s, day⟩ }

/-- Čl. 295 (quoted above): not filing within 30 days is fined, so the body must file by then. -/
def thirtyDays : Norm Debtor Nat :=
  { source := law "čl. 295"
    scope := bodyMustFile
    deontic := .duty fun _ day => day ≤ 30 }

/-- An insolvent company. -/
def company : Debtor := ⟨true, true⟩

/-- **The conflict.** A company becomes insolvent on 1 March. Its director needs until 15 April, the 45th day, to put together the documents of čl. 58 st. 4 and files then, without delay (the open term).
Under čl. 58 the filing is in time; under čl. 295 it is a misdemeanour. Both provisions speak of the same body and the same omission, in one act without a clause on priority. -/
theorem conflict (h : Determined [withoutDelay] ⟨company, 45⟩) : GenuineConflict sixtyDays thirtyDays :=
  ⟨company,
    ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩, Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩, 45,
      ⟨by decide, h _ (List.mem_singleton.2 rfl)⟩, by show ¬ (45 ≤ 30); decide⟩,
    unsettled_within_act rfl rfl (fun _ => Iff.rfl) (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-! ## The same from the side of whoever decides on the misdemeanour -/

inductive Decision where
  | fines
  | doesNotFine
  deriving DecidableEq, Repr

/-- Čl. 295: the body that did not file within 30 days 'kaznit će se'. -/
def fineAfter30 : Norm Filing Decision :=
  { source := law "čl. 295"
    scope := fun s => bodyMustFile s.debtor ∧ 30 < s.day
    deontic := .duty fun _ c => c = .fines }

/-- Čl. 58 st. 15 read conversely: it makes the omission a misdemeanour after 60 days, so a filing within them is none. An inference: st. 15 does not say it in words. -/
def noFineWithin60 : Norm Filing Decision :=
  { source := law "čl. 58 st. 15"
    scope := fun s => bodyMustFile s.debtor ∧ s.day ≤ 60
    deontic := .duty fun _ c => c ≠ .fines }

/-- For the filing of the 45th day one paragraph demands the fine and the other excludes it, whatever 'bez odgađanja' means. The conditions cross. -/
theorem conflict_offence : GenuineConflict fineAfter30 noFineWithin60 :=
  ⟨⟨company, 45⟩,
    ⟨Norm.applies_of_no_exceptions rfl ⟨⟨rfl, rfl⟩, by decide⟩, Norm.applies_of_no_exceptions rfl ⟨⟨rfl, rfl⟩, by decide⟩, fun _ h => h.2 h.1⟩,
    unsettled_within_act_of_incomparable rfl
      (not_moreSpecific_of (t := ⟨company, 90⟩) ⟨⟨rfl, rfl⟩, by decide⟩ (fun h => absurd h.2 (by decide)))
      (not_moreSpecific_of (t := ⟨company, 10⟩) ⟨⟨rfl, rfl⟩, by decide⟩ (fun h => absurd h.2 (by decide)))
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-! ## The readings not taken -/

/-- Čl. 58 st. 6 as an outer limit only, which gives the body no time of its own. -/
def outerLimit : Norm Debtor Nat :=
  { source := law "čl. 58 st. 6", scope := bodyMustFile, deontic := .duty fun _ day => day ≤ 60 }

/-- Two time limits can be met together: whoever files within 30 days meets both. -/
theorem no_collision_if_outer_limit_only (s : Debtor) : ¬ Collide outerLimit thirtyDays s :=
  fun h => h.2.2 30 ⟨by show 30 ≤ 60; decide, by show 30 ≤ 30; decide⟩

/-- Čl. 58 st. 6 and 15 taken whole, for the body and the individual debtor alike. -/
def sixtyDaysForAll : Norm Debtor Nat := { sixtyDays with scope := fun s => s.insolvent = true }

/-- Compared so, čl. 295 is the narrower rule and prevails. Not taken: st. 15 names the body beside the debtor ('stečajni dužnik, odnosno organ …'), and čl. 295 refers to the same st. 6 and 15. -/
theorem settled_if_compared_whole : Settled thirtyDays sixtyDaysForAll :=
  settled_specialis_within_act rfl rfl rfl
    ⟨fun _ h => h.1, ⟨true, false⟩, rfl, fun h => Bool.noConfusion h.2⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

end BihLaw.Findings.Bih3695
