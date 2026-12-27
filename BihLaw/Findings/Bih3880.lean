import BihLaw.Defects

/-!
# BIH-3880: the defendant who asks for a court decision must appear on the day named in the misdemeanour order (Brčko Zakon o prekršajima čl. 39 st. 1), which may lie before the order reached them

Formalized in MH-2597 with its twins in the laws of the Federation (BIH-3881) and the state (BIH-3882). One question, decided once; each law's own rules were read.

**The duty**, čl. 39 st. 1: 'Okrivljeni koji primi prekršajni nalog i želi da se o predmetu odluči pred sudom dužan je: a) da zatraži sudsko odlučivanje, potpisivanjem prekršajnog naloga na odgovarajućem mjestu i dostavljanjem sudu prije isteka roka određenog prekršajnim nalogom; b) da se pojavi pred sudom na dan i u vrijeme određeno za usmeni pretres po prekršajnom nalogu ili, ako datum nije naveden, onda na dan koji je sud odredio za usmeni pretres.' Both items bind the defendant ('i' in the FBiH and state laws; a list of what one is 'dužan' in the Brčko law).

**The day.** čl. 35 st. 6: 'Ako između ovlaštenog organa i suda postoji dogovor prekršajnim nalogom se može odrediti datum i vrijeme usmenog pretresa, koje ne može biti kraće od osam dana od dana izdavanja prekršajnog naloga.' The distance is counted from the *issue* of the order.

**The time to ask.** čl. 35 st. 1 tač. m: 'okrivljeni mora zatražiti sudsko odlučivanje o prekršajnom nalogu u roku od osam (8) dana od dana uručenja'. That time is counted from *delivery*.

**Delivery**, čl. 36 st. 2 and 3: in person or by post; the date is that of receipt, 'odnosno dan kada ga je lično primio putem pošte'. No provision says how soon after issue the order must arrive.

**No way out in the law.** Čl. 45 st. 3: the court sets a day for a timely request only 'ako datum i vrijeme usmenog pretresa nisu već određeni u skladu s članom 35 stavom 6'; where they are, it only tells the body and the injured party of the request (st. 4). Čl. 46 st. 1 and 2: whoever does not appear on the day set under čl. 35 st. 6 'smatra se da je prihvatio odgovornost' and the order becomes final. The court may postpone a hearing to summon witnesses or obtain documents, asked for before it (čl. 49, 50). Restoration (čl. 77 st. 2) asks for proof that the order was not served 'i' that the absence was excused; it lifts consequences and does not make the past day attainable.

**What complying means** (`Meets`). The duty is that of a defendant who has *received* the order, so asking comes no earlier than delivery, and the hearing on the request is attended no earlier than the request. The day is the one the order names; only
'ako datum nije naveden' is it one the court sets.

**Reading** (`Reading`). If a named day that has passed counted as no day named, the court would set another and nothing would be impossible (`not_defect_if_past_day_counts_as_none`). Čl. 45 st. 3 and 4 speak against it: they ask whether a day was set in the order, not whether it is still to come.

**Not this defect:** an order delivered before the hearing can be obeyed by asking at once (`meetable_if_delivered_in_time`), though a request on the last day may then come too late (`last_day_too_late`). Unlike in BIH-1781, the one bound, the
defendant, chooses neither the day nor the way of delivery.
-/

namespace BihLaw.Findings.Bih3880

/-- A misdemeanour order and its delivery. Days are calendar days on one count. -/
structure Order where
  /-- the defendant received the order and wants a court to decide -/
  receivedAndWantsCourt : Bool
  /-- no residence in Bosnia and Herzegovina, and the fine offered for payment was not paid (čl. 40 st. 2) -/
  nonResidentUnpaid : Bool
  /-- the issuing body and the court have agreed that orders may name the hearing -/
  agreement : Bool
  /-- the order names the day of the hearing -/
  namesDay : Bool
  /-- the day of issue -/
  issued : Nat
  /-- the day of delivery -/
  delivered : Nat
  /-- the day of the hearing named in the order (no meaning if none is named) -/
  hearing : Nat
  /-- how many days after delivery the court would hold the hearing if it had to set the day itself -/
  courtDelay : Nat
  deriving Repr

/-- What the defendant does: the day the signed copy goes to the court, the day of appearance. -/
structure Acts where
  asked : Nat
  appeared : Nat
  deriving Repr

/-- What a named day that had passed at delivery counts as. -/
inductive Reading where
  | asWritten
  | pastDayCountsAsNone
  deriving Repr, DecidableEq

/-- The order's day binds: it is named and, on the lenient reading, had not passed at delivery. -/
def namedDayBinds (r : Reading) (o : Order) : Prop :=
  o.namesDay = true ∧ (r = .pastDayCountsAsNone → o.delivered ≤ o.hearing)

/-- Both items of the duty, done after receipt: asked within eight days of delivery, appeared on the right day and not before asking. -/
def Meets (r : Reading) (o : Order) (c : Acts) : Prop :=
  o.delivered ≤ c.asked ∧ c.asked ≤ o.delivered + 8 ∧ c.asked ≤ c.appeared ∧
    (namedDayBinds r o → c.appeared = o.hearing) ∧ (¬ namedDayBinds r o → c.appeared = o.delivered + o.courtDelay)

def source (article : String) : Source :=
  { jurisdiction := .brcko, rank := .law, act := "Zakon o prekršajima Brčko distrikta BiH", gazette := "Službeni glasnik Brčko distrikta BiH 24/07, 6/12, 11/12, 29/16, 6/22", article }

/-- čl. 40 st. 2: 'Ukoliko okrivljeni iz stava 1 ovog člana ne plati novčanu kaznu, smatra se da je podnio zahtjev za sudsko odlučivanje i predstavnik ovlaštenog organa može okrivljenog odmah izvesti pred sud.' Such a defendant need not ask. -/
def nonResident : Exception Order := { source := source "čl. 40 st. 2", holds := fun o => o.nonResidentUnpaid = true }

/-- čl. 39 st. 1 (quoted above). Conditions: the order was received and a court decision is wanted; it was issued no later than delivered; a day it names rests on an agreement with the court and is at least eight days after issue (čl. 35 st. 6). -/
def duty (r : Reading) : Norm Order Acts :=
  { source := source "čl. 39 st. 1"
    scope := fun o => o.receivedAndWantsCourt = true ∧ o.issued ≤ o.delivered ∧
      (o.namesDay = true → o.agreement = true ∧ o.issued + 8 ≤ o.hearing)
    exceptions := [nonResident]
    deontic := .duty (Meets r) }

/-- Whenever the order arrives after the day it names, no conduct meets the duty. -/
theorem impossible_after_hearing (o : Order) (hn : o.namesDay = true) (h : o.hearing < o.delivered) :
    ∀ c, ¬ Meets .asWritten o c := by
  intro c ⟨h1, _, h3, h4, _⟩
  have := h4 ⟨hn, fun e => Reading.noConfusion e⟩
  omega

/-- Issued on day 1, hearing on day 9, delivered by post on day 10; the defendant has residence in Bosnia and Herzegovina. -/
def witness : Order :=
  { receivedAndWantsCourt := true, nonResidentUnpaid := false, agreement := true, namesDay := true
    issued := 1, delivered := 10, hearing := 9, courtDelay := 30 }

theorem duty_applies (r : Reading) : (duty r).applies witness := by
  refine ⟨by simp [duty, witness], ?_⟩
  intro e he
  simp only [duty, List.mem_singleton] at he
  subst he
  simp [nonResident, witness]

/-- The witness in words: an order issued on 1 June names a hearing on 9 June, the eighth day after issue, under an agreement with the court. It reaches the defendant by post on 10 June. They want a court to decide and may ask until 18 June, but must appear on 9 June, which is over. No act of theirs meets the duty. -/
theorem defect : ImpossibleDuty (duty .asWritten) :=
  (impossibleDuty_iff rfl).2 ⟨witness, duty_applies _, impossible_after_hearing witness rfl (by decide)⟩

/-! ## Controls -/

/-- If a named day already past at delivery counted as none, the duty could always be met: ask at once and come on the day named or set. -/
theorem not_defect_if_past_day_counts_as_none : ¬ ImpossibleDuty (duty .pastDayCountsAsNone) := by
  refine not_impossibleDuty_of_meetable rfl ?_
  intro o _
  by_cases hb : namedDayBinds .pastDayCountsAsNone o
  · have := hb.2 rfl
    exact ⟨⟨o.delivered, o.hearing⟩, Nat.le_refl _, by simp, this, fun _ => rfl, fun h => absurd hb h⟩
  · exact ⟨⟨o.delivered, o.delivered + o.courtDelay⟩, Nat.le_refl _, by simp, by simp, fun h => absurd h hb, fun _ => rfl⟩

/-- An order delivered no later than the day it names can be obeyed by asking at once. So the defect would be gone if the day were counted from delivery. -/
theorem meetable_if_delivered_in_time (o : Order) (hn : o.namesDay = true) (h : o.delivered ≤ o.hearing) :
    ∃ c, Meets .asWritten o c :=
  have hb : namedDayBinds .asWritten o := ⟨hn, fun e => Reading.noConfusion e⟩
  ⟨⟨o.delivered, o.hearing⟩, Nat.le_refl _, by simp, h, fun _ => rfl, fun hx => absurd hb hx⟩

/-- An order that names no day can always be obeyed. -/
theorem meetable_if_no_day_named (o : Order) (hn : o.namesDay = false) : ∃ c, Meets .asWritten o c :=
  have hb : ¬ namedDayBinds .asWritten o := fun h => Bool.noConfusion (hn.symm.trans h.1)
  ⟨⟨o.delivered, o.delivered + o.courtDelay⟩, Nat.le_refl _, by simp, by simp, fun h => absurd h hb, fun _ => rfl⟩

/-- Even with delivery before the hearing, a request made on the eighth day is too late when the hearing falls within those eight days. -/
theorem last_day_too_late (o : Order) (c : Acts) (hn : o.namesDay = true) (h : o.hearing < o.delivered + 8)
    (hc : c.asked = o.delivered + 8) : ¬ Meets .asWritten o c := by
  intro ⟨_, _, h3, h4, _⟩
  have := h4 ⟨hn, fun e => Reading.noConfusion e⟩
  omega

end BihLaw.Findings.Bih3880
