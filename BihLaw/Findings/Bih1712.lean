import BihLaw.Defects

/-!
# BIH-1712: the former residence of a returnee deregistered within 15 days of the facilitated registration, by a procedure that waits for the identity card

* State Zakon o prebivalištu i boravištu državljana Bosne i Hercegovine (residence law; Službeni glasnik BiH 32/01, 56/08,
  58/15) čl. 22:
  - st. 1: "Odmah nakon izdavanja lične karte povratniku u njegovom prebivalištu prije sukoba, nadležni organ u prebivalištu
    prije sukoba obavještava nadležni organ u mjestu u kojem je povratnik boravio kao raseljeno lice o tome da je povratnik
    ponovo uspostavio svoje prebivalište."
  - st. 2: "Nadležni organ u ranijem boravištu odmah po prijemu takve obavijesti vrši po službenoj dužnosti odjavljivanje
    povratnika iz njegovog ranijeg boravišta."
  - st. 3: "Isti nadležni organ o odjavi odmah obavještava datog državljanina i nadležni organ u ponovno
    uspostavljenom prebivalištu prije sukoba."
  - st. 4: "Ovaj postupak će se završiti u roku od 15 dana nakon što se povratnik prijavio za olakšanu ponovnu prijavu."
  - st. 5: "Ovaj član se ne odnosi na povratnika iz inostranstva."
* State Zakon o ličnoj karti državljana Bosne i Hercegovine (ID law; Službeni glasnik BiH 32/01, 16/02, 32/07, 53/07,
  56/08, 18/12) čl. 32 st. 1: "Povratnik koji ima pravo da zamijeni ličnu kartu kako je utvrđeno u ovoj glavi,
  podnosi zahtjev za zamjenu lične karte u roku od 60 dana od dana povratka u svoje mjesto prebivališta prije sukoba." Čl. 8 st. 1: "Lična karta izdaje se državljaninu koji je
  podnio zahtjev za izdavanje lične karte".

Formalized in MH-1263.

**The two applications are separate.** The residence law gives the person 60 days for the facilitated registration
(čl. 20 st. 1) and the ID law gives 60 days for the card, each counted from the return. No provision of either law
asks that both be made together. The authority cannot ask for it either: "Za olakšano ponovno prijavljivanje ne može se tražiti
nijedan drugi dokument osim dokumenata kojima se dokazuje identitet ili prebivalište prije sukoba." (residence law čl. 20 st. 1). So the
card may lawfully be applied for, and issued, more than 15 days after the registration was applied for.

**The reading.** "Ovaj postupak" (st. 4) is the procedure the article describes: the notice (st. 1), the deregistration on
receiving it (st. 2), the report on the deregistration (st. 3). St. 1 places the notice after the issue of the card
("Odmah nakon izdavanja lične karte"), so a message sent earlier is not the notice of st. 1. The 15 days run from the
application for the facilitated registration, as st. 4 says, not from the issue of the card.
Where both applications are made on one day the 15 days can be kept (`meetable_if_together`): the legislature may have had
only that case in mind, but the text does not limit the duty to it.
-/

namespace BihLaw.Findings.Bih1712

open BihLaw

/-- A returnee to the residence before the conflict. Days are counted from the return (day 0). -/
structure Situation where
  /-- the returnee has the right to the facilitated registration (čl. 18: deregistered before the law entered into force; or
  čl. 19 st. 2) and has applied for it; one never deregistered registers nothing (čl. 17) -/
  facilitated : Bool
  /-- the returnee came back from abroad, not from a residence as a displaced person in BiH -/
  fromAbroad : Bool
  /-- the day the person applied for the facilitated registration -/
  registered : Nat
  /-- the day the person applied for the identity card -/
  cardApplied : Nat
  /-- the day the identity card was issued -/
  cardIssued : Nat

/-- What the two authorities do: the days of the notice (st. 1), the deregistration (st. 2) and the report on it (st. 3). -/
structure Procedure where
  notice : Nat
  deregistration : Nat
  report : Nat

/-- Everything before the procedure was done within the time the laws give: both applications within 60 days (residence
law čl. 20 st. 1; ID law čl. 32 st. 1), the card issued after its application and within 15 days of it (ID law čl. 16 st. 3). -/
def Lawful (s : Situation) : Prop :=
  s.registered ≤ 60 ∧ s.cardApplied ≤ 60 ∧ s.cardApplied ≤ s.cardIssued ∧ s.cardIssued ≤ s.cardApplied + 15

/-- Residence law čl. 22 st. 4 with st. 1 to 3 and 5 (quoted above).

Conditions encoded: a returnee who has applied for the facilitated registration (st. 1, 4), not one from abroad (st. 5); the
card has been issued on `cardIssued`, so the procedure has begun.

Complying (conduct: the days of the three steps): the notice not before the card is issued, the deregistration not before
the notice, the report not before the deregistration, and the last of them no later than the 15th day after the
application for the registration. "Odmah" in st. 1 to 3 is left out, which only helps compliance. -/
def finishIn15Days : Norm Situation Procedure :=
  { source :=
      { jurisdiction := .state, rank := .law,
        act := "Zakon o prebivalištu i boravištu državljana Bosne i Hercegovine",
        gazette := "Službeni glasnik BiH 32/01, 56/08, 58/15",
        article := "čl. 22 st. 4" }
    enacted := 20020127
    scope := fun s => s.facilitated = true ∧ s.fromAbroad = false
    deontic := .duty fun s p =>
      s.cardIssued ≤ p.notice ∧ p.notice ≤ p.deregistration ∧ p.deregistration ≤ p.report ∧
        p.report ≤ s.registered + 15 }

/-- The witness: the registration applied for on day 1, the card applied for and issued on day 50. -/
def witness : Situation :=
  { facilitated := true, fromAbroad := false, registered := 1, cardApplied := 50, cardIssued := 50 }

/-- The person and the authority that issued the card kept every time limit. -/
theorem witness_lawful : Lawful witness := by
  unfold Lawful witness
  decide

/-- The duty is impossible exactly where the card is issued more than 15 days after the registration was applied for. -/
theorem impossible_iff (s : Situation) (h : finishIn15Days.scope s) :
    ImpossibleDutyAt finishIn15Days s ↔ s.registered + 15 < s.cardIssued := by
  constructor
  · intro hi
    refine Nat.lt_of_not_le fun hle => ?_
    exact hi.2 ⟨s.cardIssued, s.cardIssued, s.cardIssued⟩
      ⟨Nat.le_refl _, Nat.le_refl _, Nat.le_refl _, hle⟩
  · intro hlt
    refine ⟨Norm.applies_of_no_exceptions rfl h, ?_⟩
    intro p hp
    obtain ⟨h1, h2, h3, h4⟩ := hp
    omega

/-- **BIH-1712.** A returnee applies for the facilitated registration on the first day after the return and, lawfully, for the
identity card on the fiftieth.
The procedure opens with the notice sent after the card is issued, on day 50 at the earliest, and had to end by day 16. -/
theorem defect : ImpossibleDuty finishIn15Days :=
  ⟨witness, (impossible_iff witness ⟨rfl, rfl⟩).2 (by decide)⟩

/-- Control: where both applications are made on one day and the card is issued in time, the duty can be met. -/
theorem meetable_if_together (s : Situation) (hl : Lawful s) (h : s.cardApplied = s.registered) :
    ¬ ImpossibleDutyAt finishIn15Days s := by
  intro hi
  have := (impossible_iff s hi.1.1).1 hi
  obtain ⟨_, _, _, h4⟩ := hl
  omega

end BihLaw.Findings.Bih1712
