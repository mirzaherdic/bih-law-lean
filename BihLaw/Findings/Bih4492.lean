import BihLaw.Defeasible

/-!
# BIH-4492: refund of sick pay for low pay, Kanton Sarajevo: at most 80 % of the earlier pay (čl. 6 st. 1) vs at least the lowest net pay (čl. 7 st. 1)

Examined in MH-3808; rejected. Pravilnik o naknadi plaće za vrijeme privremene spriječenosti za rad na teret sredstava Zavoda (42/24, 45/24):

* čl. 6 st. 1: 'Najviši iznos naknade plaće … koji se refundira obvezniku uplate doprinosa, odnosno poslodavcu je 80% od plaće koja je isplaćena osiguraniku u
  mjesecu koji je prethodio mjesecu u kojem je nastupila privremena spriječenost za rad.'
* čl. 7 st. 1: 'Najniži iznos naknade plaće … koji Zavod refundira … je najniža neto plaća utvrđena Odlukom o iznosu najniže plaće …, a ne više od iznosa koji je
  poslodavac isplatio osiguraniku u mjesecu koji prethodi mjesecu kada je nastupila privremena spriječenost za rad.' St. 2: except the self-employed whose base
  is lower than the lowest pay.

**The reading.** Čl. 7 is the exception of čl. 6 for low pay. Its words have work to do only there:
* the floor of čl. 7, min(L, pay), is above 80 % of the pay exactly where the pay is below 1.25 L (`floor_matters_iff`). Above that a refund at the 80 % of čl. 6
  always meets čl. 7 (`floor_idle`), and the employer may not pay the worker less than 80 % of the base (čl. 5 st. 1, law čl. 47 st. 1). If čl. 6
  prevailed, čl. 7 would raise no refund;
* čl. 7 has a ceiling of its own for these cases, the whole earlier pay ('a ne više od iznosa koji je poslodavac isplatio'). Under the 80 % of čl. 6 it could
  never be reached;
* the same act and its law put the same floor beside the same share: čl. 6 st. 2 ('80% …, a koji ne može biti niži od iznosa minimalne plaće'), čl. 5 st. 1, and FBiH
  Zakon o zdravstvenom osiguranju čl. 47 st. 1 ('s tim da ne može biti niža od iznosa minimalne plaće').
This is an inference; neither article names the other.

**The other reading** (control, `conflict_side_by_side`): two limits side by side, neither giving way. Then they collide and nothing in the act orders them.
-/

namespace BihLaw.Findings.Bih4492

/-- A full month of sick leave on the institute's account. The worker had pay in the month before (otherwise čl. 6 st. 2). Amounts in fening, net. -/
structure Claim where
  /-- 'plaća koja je isplaćena osiguraniku u mjesecu koji je prethodio' -/
  earlierPay : Nat
  /-- 'najniža neto plaća' of the Government's decision -/
  lowestPay : Nat
  /-- self-employed with the base of čl. 3 st. 2, and that base is below the lowest pay (čl. 7 st. 2) -/
  lowBaseSelfEmployed : Bool

/-- What the institute refunds for the month, in fening. -/
abbrev Refund := Nat

def rulebook (article : String) : Source :=
  { jurisdiction := .canton "Sarajevo", rank := .bylaw
    act := "Pravilnik o naknadi plaće za vrijeme privremene spriječenosti za rad na teret sredstava Zavoda zdravstvenog osiguranja Kantona Sarajevo"
    gazette := "Službene novine Kantona Sarajevo 42/24, 45/24", article := article }

/-- The lowest refund of čl. 7 st. 1: the lowest net pay, but not more than the earlier pay. -/
def floor (c : Claim) : Nat := min c.lowestPay c.earlierPay

/-- Čl. 7 st. 1 (quoted above). Every claim, except those of st. 2. Compliant: at least the floor. -/
def lowest : Norm Claim Refund :=
  { source := rulebook "čl. 7 st. 1"
    enacted := 20241101
    scope := fun _ => True
    exceptions := [{ source := rulebook "čl. 7 st. 2", holds := fun c => c.lowBaseSelfEmployed = true }]
    deontic := .duty fun c r => floor c ≤ r }

/-- Čl. 6 st. 1 as it stands alone. Every claim with earlier pay. Compliant: at most 80 % of it. -/
def highestAlone : Norm Claim Refund :=
  { source := rulebook "čl. 6 st. 1"
    enacted := 20241101
    scope := fun _ => True
    deontic := .duty fun c r => 100 * r ≤ 80 * c.earlierPay }

/-- Čl. 6 st. 1 with čl. 7 as its exception where the floor is above the 80 % (the reading taken). -/
def highest : Norm Claim Refund :=
  { highestAlone with
    exceptions := [{ source := rulebook "čl. 7 st. 1"
                     holds := fun c => c.lowBaseSelfEmployed = false ∧ 80 * c.earlierPay < 100 * floor c }] }

/-- The floor is above the 80 % exactly for some earlier pay below 1.25 times the lowest pay. -/
theorem floor_matters_iff (c : Claim) :
    80 * c.earlierPay < 100 * floor c ↔ 0 < c.earlierPay ∧ 80 * c.earlierPay < 100 * c.lowestPay := by
  unfold floor
  omega

/-- Elsewhere a refund of the full 80 % meets čl. 7 by itself (80 % in whole fening: `r`). -/
theorem floor_idle (c : Claim) (h : 100 * c.lowestPay ≤ 80 * c.earlierPay) (r : Nat) (hr : 100 * r = 80 * c.earlierPay) :
    floor c ≤ r := by
  unfold floor
  omega

/-- On the reading taken nothing collides: where čl. 6 governs, the floor itself keeps within it. -/
theorem not_genuine : ¬ GenuineConflict highest lowest := by
  intro ⟨c, ⟨ha, hb, h⟩, _⟩
  have hs : ¬ c.lowBaseSelfEmployed = true := hb.2 _ (List.mem_singleton.2 rfl)
  have hs' : c.lowBaseSelfEmployed = false := by
    cases hc : c.lowBaseSelfEmployed
    · rfl
    · exact absurd hc hs
  have hn := ha.2 _ (List.mem_singleton.2 rfl)
  exact h (floor c) ⟨Nat.le_of_not_lt fun hl => hn ⟨hs', hl⟩, Nat.le_refl _⟩

/-- Control, the reading not taken: the two limits side by side. A worker who was paid exactly the lowest pay (1.000 KM, an assumed sum): at most 800 KM and at
least 1.000 KM. Same act, same conditions, no clause on priority. -/
theorem conflict_side_by_side : GenuineConflict highestAlone lowest := by
  refine ⟨⟨100000, 100000, false⟩, ⟨Norm.applies_of_no_exceptions rfl trivial, ⟨trivial, ?_⟩, ?_⟩,
    unsettled_within_act rfl rfl (fun _ => Iff.rfl) (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩
  · intro e he
    simp only [lowest, List.mem_singleton] at he
    subst he
    exact Bool.noConfusion
  · intro (r : Nat) ⟨h1, h2⟩
    have h1 : 100 * r ≤ 80 * 100000 := h1
    have h2 : 100000 ≤ r := Nat.le_trans (by decide) h2
    omega

end BihLaw.Findings.Bih4492
