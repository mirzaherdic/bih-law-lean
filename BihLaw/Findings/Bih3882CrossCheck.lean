import BihLaw.Defects

/-!
# BIH-3882, cross-check (MH-2604)

Written from the claim and the corpus only. The state misdemeanour law: a defendant who asks for a court decision on a
misdemeanour order must appear at the hearing the order names. That hearing may be eight days after the order is **issued**,
while the time to ask runs eight days from its **delivery**, so the named day can be over before the order arrives.
-/

namespace BihLaw.Findings.Bih3882CrossCheck

/-- How the order was delivered. -/
inductive Delivery where
  | inPerson | byPost | byPostAbroad
  deriving DecidableEq

/-- An order and a request for a court decision; days are counted from any day before the issue. -/
structure OrderCase where
  issued : Nat
  /-- The authority and the court have agreed that orders may name hearings. -/
  agreement : Bool
  /-- The day of the hearing the order names, if it names one. -/
  named : Option Nat
  delivery : Delivery
  /-- The day on which the authority hands the order to the post (or to the defendant). -/
  posted : Nat
  delivered : Nat
  /-- The day on which the defendant hands the request to the court. -/
  requested : Nat

/-- The day on which the defendant comes to the court for the hearing. -/
structure Appearance where
  day : Nat

/-- An order may name a hearing. čl. 28 st. 6: "Ukoliko postoji dogovor između ovlaštenog organa i suda, prekršajnim nalogom može se odrediti datum i vrijeme
usmenog pretresa, koji ne može biti kraći od osam dana od datuma izdavanja prekršajnog naloga." -/
def NamedLawfully (s : OrderCase) (h : Nat) : Prop :=
  s.named = some h ∧ s.agreement = true ∧ s.issued + 8 ≤ h

/-- Delivery. čl. 29 st. 3: delivery by post is taken to be made "po proteku pet radnih dana ako se uručenje vrši u Bosni i Hercegovini i 10
radnih dana ako se uručenje vrši van teritorije Bosne i Hercegovine nakon što ga je ovlašteni organ predao na poštu". Working
days are at least as many calendar days; no article says when the order must be posted. -/
def DeliveredLawfully (s : OrderCase) : Prop :=
  s.issued ≤ s.posted ∧
    match s.delivery with
    | .inPerson => s.delivered = s.posted
    | .byPost => s.posted + 5 ≤ s.delivered
    | .byPostAbroad => s.posted + 10 ≤ s.delivered

/-- The request is in time. čl. 28 st. 1 tač. l: "… okrivljeni mora zatražiti sudsko odlučivanje o prekršajnom nalogu u roku od osam dana od dana uručenja". -/
def InTime (s : OrderCase) : Prop :=
  s.delivered ≤ s.requested ∧ s.requested ≤ s.delivered + 8

/-- čl. 32 st. 1: "Okrivljeni koji primi prekršajni nalog i želi da se o predmetu odluči pred sudom mora da: a) zatraži sudsko
odlučivanje … i dostaviti je sudu u roku određenom u prekršajnom nalogu, i b) se pojavi pred sudom na dan i u vrijeme određeno
za usmeni pretres po prekršajnom nalogu, ili, ako datum nije naveden, onda na dan koji je sud odredio za usmeni pretres."

Scope: the defendant received the order and asked in time, and the order lawfully names a hearing (the limb 'ako datum nije
naveden' is the court's own day and is not at issue).

Complying: to appear on the named day. The duty is that of a defendant who has received the order ('koji primi'), so
an appearance can only be on the day of delivery or later; this is the weaker demand, since the wish for a decision
shows only in the request. No other day is open:
The state law lets the court set a day only "ako datum nije naveden" (čl. 32 st. 1 tač. b). -/
def appearAtNamedHearing : Norm OrderCase Appearance :=
  { source := { jurisdiction := .state, rank := .law, act := "Zakon o prekršajima",
                gazette := "Službeni glasnik BiH 41/07, 18/12, 36/14, 81/15, 65/20",
                article := "čl. 32 st. 1 tač. b" }
    enacted := 20070612
    scope := fun s => (∃ h, NamedLawfully s h) ∧ DeliveredLawfully s ∧ InTime s
    deontic := .duty fun s c => s.named = some c.day ∧ s.delivered ≤ c.day }

/-- Issued on Thursday, day 10, with a hearing on Friday, day 18; posted on Monday, day 14, so delivered (five working days)
on Monday, day 21; the defendant asks on day 22, the second day of eight. -/
def witness : OrderCase :=
  { issued := 10, agreement := true, named := some 18, delivery := .byPost, posted := 14, delivered := 21, requested := 22 }

theorem witness_governed : appearAtNamedHearing.applies witness :=
  Norm.applies_of_no_exceptions rfl
    ⟨⟨18, by simp [NamedLawfully, witness]⟩, by simp [DeliveredLawfully, witness], by simp [InTime, witness]⟩

/-- In the witness the duty governs and no appearance complies: the only day that counts is over when the order arrives. -/
theorem defect : ImpossibleDuty appearAtNamedHearing := by
  refine ⟨witness, witness_governed, ?_⟩
  intro c ⟨hn, hd⟩
  simp only [witness, Option.some.injEq] at hn hd
  omega

/-- The general case: the duty is impossible in every governed case whose hearing day is before the delivery. -/
theorem impossible_when_hearing_precedes_delivery (s : OrderCase) (h : Nat) (hs : appearAtNamedHearing.applies s)
    (hn : s.named = some h) (hlt : h < s.delivered) : ImpossibleDutyAt appearAtNamedHearing s := by
  refine ⟨hs, ?_⟩
  intro c ⟨hc, hd⟩
  rw [hn] at hc
  have : h = c.day := Option.some.inj hc
  omega

/-- By post abroad no delay of the authority is needed: posted on the day of issue, the order is delivered after ten
working days, always later than a hearing on the eighth day. -/
theorem impossible_abroad (s : OrderCase) (hs : appearAtNamedHearing.applies s) (hp : s.delivery = .byPostAbroad)
    (hn : s.named = some (s.issued + 8)) : ImpossibleDutyAt appearAtNamedHearing s := by
  refine impossible_when_hearing_precedes_delivery s _ hs hn ?_
  have hd := hs.1.2.1
  simp only [DeliveredLawfully, hp] at hd
  omega

/-- Control: a hearing named for a day not before the delivery can be attended. -/
theorem meetable_otherwise (s : OrderCase) (h : Nat) (hn : s.named = some h) (hle : s.delivered ≤ h) :
    ¬ ImpossibleDutyAt appearAtNamedHearing s :=
  fun hi => hi.2 ⟨h⟩ ⟨hn, hle⟩

/-- Control, the repaired rule: were the hearing at least eight days after the **delivery**, the duty could always be met. -/
def repaired : Norm OrderCase Appearance :=
  { appearAtNamedHearing with
    scope := fun s => appearAtNamedHearing.scope s ∧ ∀ h, s.named = some h → s.delivered + 8 ≤ h }

theorem repaired_possible : ¬ ImpossibleDuty repaired := by
  refine not_impossibleDuty_of_meetable (n := repaired) rfl ?_
  intro s hs
  obtain ⟨⟨⟨h, hn⟩, _⟩, hr⟩ := hs.1
  have := hr h hn.1
  exact ⟨⟨h⟩, hn.1, by show s.delivered ≤ h; omega⟩

/-- Control: if a day already over counted as no day named ('ako datum nije naveden'), the duty would be to come on a day
the court sets after the request, which can be met. The words speak of a day not named, not of one that has passed. -/
def readAsNotNamed : Norm OrderCase Appearance :=
  { appearAtNamedHearing with
    deontic := .duty fun s c => s.delivered ≤ c.day ∧ (s.named = some c.day ∨
      ((∀ h, s.named = some h → h < s.delivered) ∧ s.requested ≤ c.day)) }

theorem possible_if_read_as_not_named : ¬ ImpossibleDuty readAsNotNamed := by
  refine not_impossibleDuty_of_meetable (n := readAsNotNamed) rfl ?_
  intro s hs
  obtain ⟨⟨h, hn⟩, _, hi⟩ := hs.1
  by_cases hle : s.delivered ≤ h
  · exact ⟨⟨h⟩, hle, Or.inl hn.1⟩
  · refine ⟨⟨s.requested⟩, hi.1, Or.inr ⟨?_, Nat.le_refl _⟩⟩
    intro k hk
    rw [hn.1] at hk
    have := Option.some.inj hk
    omega

end BihLaw.Findings.Bih3882CrossCheck
