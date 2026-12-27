import BihLaw.Defects

/-!
# BIH-3882: the defendant who asks for a court decision must appear on the day named in the misdemeanour order (state Zakon o prekršajima čl. 32 st. 1), which may lie before the order reached them

Formalized in MH-2597 with its twins in the laws of Brčko (BIH-3880) and the Federation (BIH-3881). One question, decided once; each law's own rules were read.

**The duty**, čl. 32 st. 1: 'Okrivljeni koji primi prekršajni nalog i želi da se o predmetu odluči pred sudom mora da: a) zatraži sudsko odlučivanje tako što će na odgovarajućem mjestu potpisati jednu kopiju prekršajnog naloga i dostaviti je sudu u roku određenom u prekršajnom nalogu, i b) se pojavi pred sudom na dan i u vrijeme određeno za usmeni pretres po prekršajnom nalogu, ili, ako datum nije naveden, onda na dan koji je sud odredio za usmeni pretres.' Both items bind the defendant ('i' in the FBiH and state laws; a list of what one is 'dužan' in the Brčko law).

**The day.** čl. 28 st. 6: 'Ukoliko postoji dogovor između ovlaštenog organa i suda, prekršajnim nalogom može se odrediti datum i vrijeme usmenog pretresa, koji ne može biti kraći od osam dana od datuma izdavanja prekršajnog naloga.' The distance is counted from the *issue* of the order.

**The time to ask.** čl. 28 st. 1 tač. l: 'okrivljeni mora zatražiti sudsko odlučivanje o prekršajnom nalogu u roku od osam dana od dana uručenja'. That time is counted from *delivery*.

**Delivery**, čl. 29 st. 3: for an order sent by post 'smatrat će se da je dostavljanje izvršeno po proteku pet radnih dana ako se uručenje vrši u Bosni i Hercegovini i 10 radnih dana ako se uručenje vrši van teritorije Bosne i Hercegovine nakon što ga je ovlašteni organ predao na poštu'. Working days are at least as many calendar days, so only that lower bound is used. The law itself thus puts delivery abroad after a hearing set for the eighth or ninth day (`impossible_by_post_abroad`). Whether the Constitutional Court's decisions on the same presumption in the FBiH law (U-16/21, U-18/22) touch this one was not searched; without it the witness stands, as in the two twins.

**No way out in the law.** This law has no rule on setting the hearing; the courts apply the misdemeanour law of their entity or the District (čl. 8 st. 1). The FBiH law (čl. 65 st. 3 and 4) and the Brčko law (čl. 45 st. 3 and 4) have the court set a day only where the order names none, and turn absence into acceptance (čl. 66; čl. 46). The RS law knows no hearing day in the order: its hearing is scheduled on the request (čl. 187 st. 1, 188 st. 1), so a court there may be readier to set another day. The duty here still names the day in the order.

**What complying means** (`Meets`). The duty is that of a defendant who has *received* the order, so asking comes no earlier than delivery, and the hearing on the request is attended no earlier than the request. The day is the one the order names; only
'ako datum nije naveden' is it one the court sets.

**Reading** (`Reading`). If a named day that has passed counted as no day named, the court would set another and nothing would be impossible (`not_defect_if_past_day_counts_as_none`). The words are 'ako datum nije naveden', not 'ako je datum prošao', and the FBiH and Brčko rules on setting the day ask the same; in Republika Srpska the lenient reading is easier.

**Not this defect:** an order delivered before the hearing can be obeyed by asking at once (`meetable_if_delivered_in_time`), though a request on the last day may then come too late (`last_day_too_late`). Unlike in BIH-1781, the one bound, the
defendant, chooses neither the day nor the way of delivery.
-/

namespace BihLaw.Findings.Bih3882

/-- A misdemeanour order and its delivery. Days are calendar days on one count. -/
structure Order where
  /-- the defendant received the order and wants a court to decide -/
  receivedAndWantsCourt : Bool
  /-- no residence in Bosnia and Herzegovina, and the fine offered for payment was not paid (čl. 33) -/
  nonResidentUnpaid : Bool
  /-- the issuing body and the court have agreed that orders may name the hearing -/
  agreement : Bool
  /-- the order names the day of the hearing -/
  namesDay : Bool
  /-- the day of issue -/
  issued : Nat
  /-- sent by post -/
  byPost : Bool
  /-- delivered outside Bosnia and Herzegovina -/
  abroad : Bool
  /-- the day the order was handed over (to the post, or for delivery in another way) -/
  sent : Nat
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
  { jurisdiction := .state, rank := .law, act := "Zakon o prekršajima", gazette := "Službeni glasnik BiH 41/07, 18/12, 36/14, 81/15, 65/20", article }

/-- čl. 33: 'Ukoliko okrivljeni ne plati novčanu kaznu, smatrat će se da je podnio zahtjev za sudsko rješavanje i tada predstavnik ovlaštenog organa može odmah izvesti okrivljenog pred nadležni sud.' Such a defendant need not ask. -/
def nonResident : Exception Order := { source := source "čl. 33", holds := fun o => o.nonResidentUnpaid = true }

/-- čl. 32 st. 1 (quoted above). Conditions: the order was received and a court decision is wanted; it was issued no later than delivered and, sent by post, counts as delivered only after the working days of čl. 29 st. 3; a day it names rests on an agreement with the court and is at least eight days after issue (čl. 28 st. 6). -/
def duty (r : Reading) : Norm Order Acts :=
  { source := source "čl. 32 st. 1"
    scope := fun o => o.receivedAndWantsCourt = true ∧ o.issued ≤ o.sent ∧ o.sent ≤ o.delivered ∧
      (o.byPost = true → o.sent + (if o.abroad then 10 else 5) ≤ o.delivered) ∧
      (o.namesDay = true → o.agreement = true ∧ o.issued + 8 ≤ o.hearing)
    exceptions := [nonResident]
    deontic := .duty (Meets r) }

/-- Whenever the order arrives after the day it names, no conduct meets the duty. -/
theorem impossible_after_hearing (o : Order) (hn : o.namesDay = true) (h : o.hearing < o.delivered) :
    ∀ c, ¬ Meets .asWritten o c := by
  intro c ⟨h1, _, h3, h4, _⟩
  have := h4 ⟨hn, fun e => Reading.noConfusion e⟩
  omega

/-- Issued and posted on Monday, day 1, to an address abroad; hearing on day 9; ten working days have run by Monday, day 15; the defendant has residence in Bosnia and Herzegovina. -/
def witness : Order :=
  { receivedAndWantsCourt := true, nonResidentUnpaid := false, agreement := true, namesDay := true
    issued := 1, byPost := true, abroad := true, sent := 1, delivered := 15, hearing := 9, courtDelay := 30 }

theorem duty_applies (r : Reading) : (duty r).applies witness := by
  refine ⟨by simp [duty, witness], ?_⟩
  intro e he
  simp only [duty, List.mem_singleton] at he
  subst he
  simp [nonResident, witness]

/-- The witness in words: a person with residence in Bosnia and Herzegovina is staying abroad. An order issued and posted on Monday, 7 June, names a hearing on 15 June, the eighth day after issue, under an agreement with the court. By čl. 29 st. 3 it counts as delivered only after ten working days, on 21 June. The person wants a court to decide and may still ask, but must appear on 15 June, which is over. No act of theirs meets the duty. -/
theorem defect : ImpossibleDuty (duty .asWritten) :=
  (impossibleDuty_iff rfl).2 ⟨witness, duty_applies _, impossible_after_hearing witness rfl (by decide)⟩

/-- Every order posted abroad that names a hearing on the eighth or ninth day after issue: the law's own time of delivery makes the duty impossible. -/
theorem impossible_by_post_abroad (o : Order) (ha : (duty .asWritten).applies o) (hn : o.namesDay = true)
    (hp : o.byPost = true) (hx : o.abroad = true) (h : o.hearing ≤ o.issued + 9) : ∀ c, ¬ Meets .asWritten o c := by
  apply impossible_after_hearing o hn
  have h1 := ha.1.2.1
  have h2 := ha.1.2.2.2.1 hp
  rw [if_pos hx] at h2
  omega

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

end BihLaw.Findings.Bih3882
