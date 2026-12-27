import BihLaw.Defects

/-!
# BIH-3880, cross-check (MH-2604)

Written from the claim and the corpus only. The Brčko District misdemeanour law: a defendant who asks for a court decision on a
misdemeanour order must appear at the hearing the order names. That hearing may be eight days after the order is **issued**,
while the time to ask runs eight days from its **delivery**, so the named day can be over before the order arrives.
-/

namespace BihLaw.Findings.Bih3880CrossCheck

/-- How the order was delivered. -/
inductive Delivery where
  | inPerson | byPost
  deriving DecidableEq

/-- An order and a request for a court decision; days are counted from any day before the issue. -/
structure OrderCase where
  issued : Nat
  /-- The authority and the court have agreed that orders may name hearings. -/
  agreement : Bool
  /-- The day of the hearing the order names, if it names one. -/
  named : Option Nat
  delivery : Delivery
  delivered : Nat
  /-- The day on which the defendant hands the request to the court. -/
  requested : Nat

/-- The day on which the defendant comes to the court for the hearing. -/
structure Appearance where
  day : Nat

/-- An order may name a hearing. čl. 35 st. 6: "Ako između ovlaštenog organa i suda postoji dogovor prekršajnim nalogom se može odrediti datum i vrijeme usmenog
pretresa, koje ne može biti kraće od osam dana od dana izdavanja prekršajnog naloga." -/
def NamedLawfully (s : OrderCase) (h : Nat) : Prop :=
  s.named = some h ∧ s.agreement = true ∧ s.issued + 8 ≤ h

/-- Delivery. čl. 36 st. 3: the day of delivery is "dan kada je okrivljeni primio prekršajni nalog, odnosno dan kada ga je lično primio putem
pošte". No article gives a time within which the order must be delivered. -/
def DeliveredLawfully (s : OrderCase) : Prop :=
  s.issued ≤ s.delivered

/-- The request is in time. čl. 35 st. 1 tač. m: "… okrivljeni mora zatražiti sudsko odlučivanje o prekršajnom nalogu u roku od osam (8) dana od dana
uručenja". -/
def InTime (s : OrderCase) : Prop :=
  s.delivered ≤ s.requested ∧ s.requested ≤ s.delivered + 8

/-- čl. 39 st. 1: "Okrivljeni koji primi prekršajni nalog i želi da se o predmetu odluči pred sudom dužan je: a) da zatraži sudsko
odlučivanje … dostavljanjem sudu prije isteka roka određenog prekršajnim nalogom; b) da se pojavi pred sudom na dan i u
vrijeme određeno za usmeni pretres po prekršajnom nalogu ili, ako datum nije naveden, onda na dan koji je sud odredio za
usmeni pretres."

Scope: the defendant received the order and asked in time, and the order lawfully names a hearing (the limb 'ako datum nije
naveden' is the court's own day and is not at issue).

Complying: to appear on the named day. The duty is that of a defendant who has received the order ('koji primi'), so
an appearance can only be on the day of delivery or later; this is the weaker demand, since the wish for a decision
shows only in the request. No other day is open:
čl. 45 st. 3: the court sets a day only "ako datum i vrijeme usmenog pretresa nisu već određeni u skladu s članom 35 stavom 6";
st. 4: where they are, it only tells the authority and the injured party. čl. 46 st. 1: a defendant who does not appear at the
time set under čl. 35 st. 6 "smatra se da je prihvatio odgovornost". -/
def appearAtNamedHearing : Norm OrderCase Appearance :=
  { source := { jurisdiction := .brcko, rank := .law, act := "Zakon o prekršajima Brčko distrikta BiH",
                gazette := "Službeni glasnik Brčko distrikta BiH 24/07, 6/12, 11/12, 29/16, 6/22",
                article := "čl. 39 st. 1 tač. b" }
    scope := fun s => (∃ h, NamedLawfully s h) ∧ DeliveredLawfully s ∧ InTime s
    deontic := .duty fun s c => s.named = some c.day ∧ s.delivered ≤ c.day }

/-- Issued on day 10 with a hearing on day 18, the eighth day; delivered by post on day 20; the defendant asks on day 22,
within eight days of the delivery. -/
def witness : OrderCase :=
  { issued := 10, agreement := true, named := some 18, delivery := .byPost, delivered := 20, requested := 22 }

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

end BihLaw.Findings.Bih3880CrossCheck
