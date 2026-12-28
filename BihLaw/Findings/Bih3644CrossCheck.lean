import BihLaw.Defeasible

/-!
# BIH-3644, blind cross-check (MH-2723)

Independent second formalization, from the claim and the corpus text only. Čl. 177 st. 1 punishes depriving another of liberty in order to
force someone to do something; čl. 176 st. 2 and 3 a deprivation of liberty that lasts over 30 days or ends in death.

The liberty of the same person is the harm in both, so this is one offence described twice. Čl. 176 st. 2 names the fact ('Ako je protivpravno
oduzimanje slobode trajalo duže od trideset dana'); st. 3 grades 'krivično djelo iz stava 1'. The proof rests on st. 2.

Čl. 49 st. 1 binds the court to 'granicama koje su zakonom propisane za to krivično djelo'; prison lasts from 30 days to 20 years
(čl. 43 st. 1). With 'naročito olakšavajuće okolnosti' the court may go below a minimum (čl. 50, 51), never above a maximum. Sentences
are counted in full months; 30 days are written as one month. The code has no clause that orders these articles.
-/

namespace BihLaw.Findings.Bih3644CrossCheck

/-- Krivični zakon Brčko distrikta BiH, at the article given. -/
def kz (article : String) : Source :=
  { jurisdiction := .brcko, rank := .law
    act := "Krivični zakon Brčko distrikta Bosne i Hercegovine"
    gazette := "Službeni glasnik Brčko distrikta BiH 19/20 (prečišćeni tekst), 3/24, 14/24"
    article }

/-- The least sentence once čl. 51 st. 1 is applied to a minimum of `m` months: from ten years down to five years (a), from three years to
one (b), from two years to six months (c), from one year to three months (d), below one year to 30 days (e). A minimum between
these steps goes with the step below it. -/
def mitigatedFloor (m : Nat) : Nat :=
  if 120 ≤ m then 60 else if 36 ≤ m then 12 else if 24 ≤ m then 6 else if 12 ≤ m then 3 else 1

/-- A sentence of `p` months lies in the range `lo` to `hi`, with the minimum lowered where čl. 50 is met. -/
def InRange (mitigating : Bool) (lo hi p : Nat) : Prop :=
  (if mitigating then mitigatedFloor lo else lo) ≤ p ∧ p ≤ hi

/-- One person's taking away of another's liberty. -/
structure Situation where
  /-- 'zatvori, drži zatvorena ili … oduzme slobodu kretanja', unlawfully -/
  deprives : Bool
  /-- only 'ograniči slobodu kretanja' (čl. 177 st. 1) -/
  restricts : Bool
  /-- 's ciljem da njega ili koga drugog prisili da što učini, ne učini ili trpi' -/
  toCoerce : Bool
  days : Nat
  /-- 'na svirep način', 'teško narušeno zdravlje' or 'druge teške posljedice' (čl. 176 st. 2) -/
  otherGraveGround : Bool
  /-- the victim lost their life because of the offence (čl. 176 st. 3) -/
  victimDies : Bool
  /-- a child, a threat to kill or gravely injure, or a group (čl. 177 st. 2) -/
  graverKidnapping : Bool
  /-- released of the kidnapper's own will before the demand was met (čl. 177 st. 3) -/
  releasedFreely : Bool
  /-- 'naročito olakšavajuće okolnosti' (čl. 50) -/
  mitigating : Bool

/-- Čl. 177 st. 1: 'Ko drugog protivpravno zatvori, drži zatvorena ili mu na drugi način oduzme ili ograniči slobodu kretanja s ciljem da njega ili
koga drugog prisili da što učini, ne učini ili trpi, kaznit će se kaznom zatvora od šest mjeseci do pet godina.' -/
def kidnapping : Norm Situation Nat where
  source := kz "čl. 177 st. 1, čl. 49 st. 1"
  scope s := (s.deprives = true ∨ s.restricts = true) ∧ s.toCoerce = true
  exceptions :=
    [{ source := kz "čl. 177 st. 2", holds := fun s => s.graverKidnapping = true },
     { source := kz "čl. 177 st. 3", holds := fun s => s.releasedFreely = true }]
  deontic := .permission fun s p => InRange s.mitigating 6 60 p

/-- Čl. 176 st. 2: 'Ako je protivpravno oduzimanje slobode trajalo duže od trideset dana ili je počinjeno na svirep način ili je licu kome je
protivpravno oduzeta sloboda zbog toga teško narušeno zdravlje ili su nastupile druge teške posljedice, učinilac će se kazniti kaznom zatvora od
dvije do osam godina.' -/
def longDeprivation : Norm Situation Nat where
  source := kz "čl. 176 st. 2, čl. 49 st. 1"
  scope s := s.deprives = true ∧ (30 < s.days ∨ s.otherGraveGround = true)
  exceptions := [{ source := kz "čl. 176 st. 3", holds := fun s => s.victimDies = true }]
  deontic := .duty fun s p => InRange s.mitigating 24 96 p

/-- Čl. 176 st. 3: 'Ako je zbog krivičnog djela iz stava 1 ovoga člana lice kome je protivpravno oduzeta sloboda izgubilo život, učinilac će se kazniti
kaznom zatvora najmanje pet godina.' At most 20 years (čl. 43 st. 1). -/
def fatalDeprivation : Norm Situation Nat where
  source := kz "čl. 176 st. 3, čl. 176 st. 1, čl. 43 st. 1, čl. 49 st. 1"
  scope s := s.deprives = true ∧ s.victimDies = true
  deontic := .duty fun s p => InRange s.mitigating 60 240 p

/-- An adult is locked up for 40 days so that their brother pays a debt; the police free them. -/
def witness : Situation :=
  { deprives := true, restricts := false, toCoerce := true, days := 40, otherGraveGround := false, victimDies := false
    graverKidnapping := false, releasedFreely := false, mitigating := false }

/-- Locked up for the same purpose for five days; the victim dies because of it. -/
def fatal : Situation := { witness with days := 5, victimDies := true }

/-- Only čl. 177: a kidnapping of two days. -/
def short : Situation := { witness with days := 2 }

/-- Only čl. 176: nobody is to be forced to anything. -/
def aimless : Situation := { witness with toCoerce := false }
def aimlessFatal : Situation := { fatal with toCoerce := false }

/-- The conditions cross: the aim on one side, the time on the other. -/
theorem conflict : GenuineConflict kidnapping longDeprivation := by
  refine ⟨witness, ⟨⟨?_, ?_⟩, ⟨?_, ?_⟩, 12, ?_, ?_⟩, unsettled_within_act_of_incomparable rfl
    (not_moreSpecific_of (t := short) (by simp [kidnapping, short, witness]) (by simp [longDeprivation, short, witness]))
    (not_moreSpecific_of (t := aimless) (by simp [longDeprivation, aimless, witness]) (by simp [kidnapping, aimless, witness]))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩
  · simp [kidnapping, witness]
  · simp [kidnapping, witness]
  · simp [longDeprivation, witness]
  · simp [longDeprivation, witness]
  · simp [InRange, witness]
  · simp [InRange, witness]

/-- The fatal case, if čl. 176 st. 3 is compared on its own: one year is allowed by čl. 177 st. 1 and forbidden by čl. 176 st. 3. -/
theorem conflict_fatal : GenuineConflict kidnapping fatalDeprivation := by
  refine ⟨fatal, ⟨⟨?_, ?_⟩, ⟨?_, ?_⟩, 12, ?_, ?_⟩, unsettled_within_act_of_incomparable rfl
    (not_moreSpecific_of (t := short) (by simp [kidnapping, short, witness]) (by simp [fatalDeprivation, short, witness]))
    (not_moreSpecific_of (t := aimlessFatal) (by simp [fatalDeprivation, aimlessFatal, fatal, witness])
      (by simp [kidnapping, aimlessFatal, fatal, witness]))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩
  · simp [kidnapping, fatal, witness]
  · simp [kidnapping, fatal, witness]
  · simp [fatalDeprivation, fatal, witness]
  · simp [fatalDeprivation]
  · simp [InRange, fatal, witness]
  · simp [InRange, fatal, witness]

/-- Čl. 176 st. 1, the basic offence: 'Ko drugoga protivpravno zatvori, drži zatvorena ili mu na drugi način protivpravno oduzme slobodu kretanja'. -/
def basicDeprivation : Norm Situation Nat where
  source := kz "čl. 176 st. 1, čl. 49 st. 1"
  scope s := s.deprives = true
  deontic := .duty fun _ p => p ≤ 36

/-- Čl. 177 st. 1 for the cases of a deprivation, the mere restriction left aside. -/
def kidnappingByDeprivation : Norm Situation Nat :=
  { kidnapping with scope := fun s => s.deprives = true ∧ s.toCoerce = true }

/-- Control, the main objection: as to deprivation, čl. 177 st. 1 is the special offence beside čl. 176 st. 1. A paragraph that grades 'krivično djelo
iz stava 1' (st. 3) would then give way with it. St. 2 has no such words, so `conflict` does not rest on this. -/
theorem kidnapping_special_to_basic : Settled kidnappingByDeprivation basicDeprivation :=
  settled_specialis_within_act rfl rfl rfl
    ⟨fun _ h => h.1, aimless, by simp [basicDeprivation, aimless, witness], by simp [kidnappingByDeprivation, aimless, witness]⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- Control: comparing only deprivations changes nothing for st. 2, the conditions still cross. -/
theorem unsettled_by_deprivation :
    ¬ Settled kidnappingByDeprivation longDeprivation ∧ ¬ Settled longDeprivation kidnappingByDeprivation :=
  unsettled_within_act_of_incomparable rfl
    (not_moreSpecific_of (t := short) (by simp [kidnappingByDeprivation, short, witness]) (by simp [longDeprivation, short, witness]))
    (not_moreSpecific_of (t := aimless) (by simp [longDeprivation, aimless, witness])
      (by simp [kidnappingByDeprivation, aimless, witness]))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- Control: were the act two offences (čl. 54 st. 1), each range would bound its own sentence. -/
theorem no_collision_if_two : ∃ a b, InRange false 6 60 a ∧ InRange false 24 96 b := ⟨12, 36, by simp [InRange]⟩

end BihLaw.Findings.Bih3644CrossCheck
