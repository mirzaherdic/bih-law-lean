import BihLaw.Defeasible

/-!
# BIH-3623, cross-check (MH-2719)

Krivični zakon Brčko distrikta BiH (19/20 consolidated, 3/24, 14/24): the fine of a legal person as a multiple of the
damage or gain (čl. 148 st. 1, 2) against the limits of every fine of a legal person (čl. 136 st. 1, 2). Written from the
articles only, before the first formalization was opened. Amounts in KM.
-/

namespace BihLaw.Findings.Bih3623CrossCheck

/-- The penalty the law prescribes for the offence. The two paragraphs of čl. 148 divide all offences between them. -/
inductive Prescribed where
  /-- St. 1: 's propisanom novčanom kaznom ili kaznom zatvora do tri godine'. -/
  | upToThreeYears
  /-- St. 2: 's propisanom kaznom zatvora preko tri godine'. -/
  | overThreeYears

structure Case where
  /-- A legal person (čl. 2 st. 15) is responsible (čl. 128) for an offence of a law in Brčko (čl. 147). -/
  responsible : Bool
  /-- The court imposes a fine, and neither confiscation of property or dissolution in its place (čl. 148 st. 3, 4) nor
  a conditional sentence (čl. 140). -/
  fineImposed : Bool
  prescribed : Prescribed
  /-- The damage the offence caused or the gain it brought; 0 when there is none. -/
  amount : Nat

/-- What čl. 136 st. 2 does to the 5,000,000 KM of st. 1: 'najveća mjera izrečene novčane kazne može iznositi dvostruki
iznos te štete, odnosno koristi'. The words allow both readings; the conflict holds on each. -/
inductive Reading where
  /-- St. 2 only raises the ceiling where twice the amount is more. -/
  | raises
  /-- St. 2 replaces the ceiling where there is damage or gain. -/
  | replaces

def ceiling (r : Reading) (s : Case) : Nat :=
  if s.amount = 0 then 5000000 else
    match r with
    | .raises => max 5000000 (2 * s.amount)
    | .replaces => 2 * s.amount

/-- Čl. 148 st. 1: 'pravno lice će se kazniti novčanom kaznom do 850.000 KM ili do deseterostrukog iznosa štete
prouzrokovane ili imovinske koristi pribavljene krivičnim djelom'; st. 2: 'novčanom kaznom najmanje 2500.000 KM ili do
dvadeseterostrukog iznosa …'. The first limb of st. 2 names no ceiling, and the article no floor for the rest; both are
filled here from čl. 136 st. 1, so that the conflict rests on the multiples alone. -/
def Within148 (s : Case) (fine : Nat) : Prop :=
  5000 ≤ fine ∧
    match s.prescribed with
    | .upToThreeYears => fine ≤ 850000 ∨ fine ≤ 10 * s.amount
    | .overThreeYears => (2500000 ≤ fine ∧ fine ≤ 5000000) ∨ fine ≤ 20 * s.amount

/-- Čl. 148 st. 1 and 2, one scale for all offences. -/
def scale : Norm Case Nat where
  source := { jurisdiction := .brcko, rank := .law,
              act := "Krivični zakon Brčko distrikta Bosne i Hercegovine",
              gazette := "Službeni glasnik Brčko distrikta BiH 19/20 (prečišćeni tekst), 3/24, 14/24",
              article := "čl. 148 st. 1 i 2" }
  scope s := s.responsible = true ∧ s.fineImposed = true
  deontic := .permission Within148

/-- Čl. 136 st. 1: 'Novčana kazna koja se izriče pravnom licu ne može biti manja od 5.000 KM niti veća od 5.000.000 KM',
with st. 2 for an offence that caused damage or brought a gain. -/
def limits (r : Reading) : Norm Case Nat where
  source := { jurisdiction := .brcko, rank := .law,
              act := "Krivični zakon Brčko distrikta Bosne i Hercegovine",
              gazette := "Službeni glasnik Brčko distrikta BiH 19/20 (prečišćeni tekst), 3/24, 14/24",
              article := "čl. 136 st. 1 i 2" }
  scope s := s.responsible = true ∧ s.fineImposed = true
  deontic := .duty fun s fine => 5000 ≤ fine ∧ fine ≤ ceiling r s

/-- A company is responsible for an offence that brought it 1,000,000 KM. -/
def witness (p : Prescribed) : Case :=
  { responsible := true, fineImposed := true, prescribed := p, amount := 1000000 }

theorem unsettled (r : Reading) : ¬ Settled scale (limits r) ∧ ¬ Settled (limits r) scale :=
  unsettled_within_act rfl rfl (fun _ => Iff.rfl) (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)

theorem ceiling_le (r : Reading) (s : Case) (h : s.amount = 1000000) : ceiling r s ≤ 5000000 := by
  unfold ceiling
  rw [if_neg (by omega), h]
  cases r
  · exact Nat.max_le.2 ⟨Nat.le_refl _, by omega⟩
  · show 2 * 1000000 ≤ 5000000
    omega

theorem multiple_allowed (s : Case) (h : s.amount = 1000000) : Within148 s 6000000 := by
  unfold Within148
  refine ⟨by omega, ?_⟩
  cases s.prescribed
  · exact Or.inr (by omega)
  · exact Or.inr (by omega)

/-- A fine of 6,000,000 KM is within ten times (and twenty times) the gain, and above both 5,000,000 KM and twice the
gain: čl. 148 allows it and čl. 136 forbids it, on either reading of čl. 136 st. 2 and for offences of either paragraph
of čl. 148. -/
theorem conflict_in (r : Reading) (p : Prescribed) : GenuineConflictAt scale (limits r) (witness p) := by
  refine ⟨⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩, Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩,
    6000000, multiple_allowed _ rfl, ?_⟩, unsettled r⟩
  intro ⟨_, h⟩
  have := ceiling_le r (witness p) rfl
  omega

/-- The conflict on the reading of čl. 136 st. 2 that forbids less. -/
theorem conflict : GenuineConflict scale (limits .raises) := ⟨_, conflict_in .raises .upToThreeYears⟩

/-! ## Controls -/

/-- One paragraph of čl. 148 taken alone. -/
def paragraph (p : Prescribed) : Norm Case Nat :=
  { scale with scope := fun s => (s.responsible = true ∧ s.fineImposed = true) ∧ s.prescribed = p }

/-- Compared paragraph by paragraph, each paragraph of čl. 148 is strictly narrower than čl. 136 and would prevail. -/
theorem settled_by_paragraph (r : Reading) (p : Prescribed) : Settled (paragraph p) (limits r) := by
  refine settled_specialis_within_act rfl rfl rfl ⟨fun _ h => h.1, ?_⟩ (fun _ h => h) (fun _ h => h) (fun _ h => h)
  cases p
  · exact ⟨witness .overThreeYears, ⟨rfl, rfl⟩, fun h => nomatch h.2⟩
  · exact ⟨witness .upToThreeYears, ⟨rfl, rfl⟩, fun h => nomatch h.2⟩

/-- But then čl. 136 would keep no case at all: every fine it governs falls under one paragraph of čl. 148. A general
rule left without a case is not what *lex specialis* supposes, so the two articles are compared whole. -/
theorem no_case_left (r : Reading) (s : Case) (h : (limits r).scope s) : ∃ p, (paragraph p).scope s :=
  ⟨s.prescribed, h, rfl⟩

/-- If the multiples of čl. 148 were read as running only up to the ceiling of čl. 136, nothing would collide. No words of
čl. 148 say so. -/
theorem no_collision_if_capped (r : Reading) (s : Case) :
    ¬ Collide { scale with deontic := .permission fun s f => Within148 s f ∧ f ≤ ceiling r s } (limits r) s := by
  intro ⟨_, _, _, ⟨h, hc⟩, hn⟩
  exact hn ⟨h.1, hc⟩

end BihLaw.Findings.Bih3623CrossCheck
