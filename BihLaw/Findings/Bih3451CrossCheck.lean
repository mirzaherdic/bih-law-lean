import BihLaw.Defeasible

/-!
# BIH-3451, cross-check (MH-2515): weapon taken away when criminal proceedings are opened

Second, independent formalization, written from the claim and the articles in `corpus/` only.

Conduct (`Bool`): in the given situation the weapon, ammunition and papers are taken away **because of** the proceedings. A seizure as evidence or
as the object of the offence (canton čl. 51, FBiH law on criminal procedure) is another ground and is not meant.
-/

namespace BihLaw.Findings.Bih3451CrossCheck

inductive Penalty where
  /-- 'propisana kazna zatvora': the highest prescribed term, in years -/
  | prison (maxYears : Nat)
  /-- 'novčana kazna kao glavna kazna' -/
  | fine
  deriving Repr, DecidableEq

structure Case where
  /-- 'fizičko lice' who holds the weapon under the cantonal law -/
  naturalPersonOwner : Bool
  /-- One of the officials of čl. 2 st. 3, armed under the rules of their service -/
  serviceWeapon : Bool
  criminalOpened : Bool
  misdemeanourOpened : Bool
  /-- 'okončanje' of the proceedings -/
  ended : Bool
  penalty : Penalty
  indictmentConfirmed : Bool
  /-- 'donesena osuđujuća presuda', final or not -/
  convicted : Bool
  /-- Another law ties a restriction of rights to the opening of the proceedings. -/
  otherRestriction : Bool
  /-- The law on criminal procedure itself sets another moment for the restriction. -/
  procedureLawOtherwise : Bool
  deriving Repr

def weaponsLaw : Source :=
  { jurisdiction := .canton "Srednjobosanski", rank := .law, act := "Zakon o nabavci, držanju i nošenju oružja i municije"
    gazette := "Službene novine Srednjobosanskog kantona 12/14, 9/15, 10/22", article := "čl. 46 st. 3" }

def procedureLaw : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o krivičnom postupku Federacije Bosne i Hercegovine"
    gazette := "Službene novine Federacije BiH 35/03, 37/03 (ispr.), 56/03 (ispr.), 78/04, 28/05, 55/06, 27/07, 53/07, 9/09, 12/10, 8/13, 59/14, 74/20"
    article := "čl. 19" }

/-- Čl. 46 st. 3: 'oružje, municiju i isprave o oružju privremeno će se oduzeti fizičkom licu u slučaju pokretanja krivičnoga ili prekršajnoga
postupka, do njihova okončanja'. Čl. 2 st. 3 takes out officials armed under the rules of their service. -/
def weaponsScope (s : Case) : Prop :=
  s.naturalPersonOwner = true ∧ (s.criminalOpened = true ∨ s.misdemeanourOpened = true) ∧ s.ended = false

def serviceException : Exception Case :=
  { source := { weaponsLaw with article := "čl. 2 st. 3" }, holds := fun s => s.serviceWeapon = true }

/-- The literal reading: the taking away is due from the opening of the proceedings on. -/
def seizure : Norm Case Bool :=
  { source := weaponsLaw, scope := weaponsScope, exceptions := [serviceException], deontic := .duty fun _ c => c = true }

/-- When čl. 19 lets the consequence begin: 'nastupaju potvrđivanjem optužnice. Ako se radi o krivičnim djelima s propisanom kaznom zatvora do pet
godina ili novčanom kaznom kao glavnom kaznom, … od dana kad je donesena osuđujuća presuda, bez obzira na to je li postala pravomoćna'. -/
def begun (s : Case) : Bool :=
  match s.penalty with
  | .prison y => if y ≤ 5 then s.convicted else s.indictmentConfirmed
  | .fine => s.convicted

/-- Čl. 19. Conditions: criminal proceedings are opened, and it is prescribed that this restricts certain rights ('Kad je propisano da pokretanje
krivičnog postupka ima za posljedicu ograničenje određenih prava'), here by čl. 46 st. 3 or another law. Exception: 'ako ovim zakonom nije drugačije
određeno'. Misdemeanour proceedings are outside it, so a seizure is not judged where those are open too. -/
def moment : Norm Case Bool :=
  { source := procedureLaw, enacted := 20030801
    scope := fun s => s.criminalOpened = true ∧ s.misdemeanourOpened = false ∧ (s.naturalPersonOwner = true ∨ s.otherRestriction = true)
    exceptions := [{ source := procedureLaw, holds := fun s => s.procedureLawOtherwise = true }]
    deontic := .duty fun s c => c = true → begun s = true }

/-- A hunter with a registered rifle; proceedings are open for an offence with up to three years of prison, not committed with the rifle; no
judgment yet. -/
def witness : Case :=
  { naturalPersonOwner := true, serviceWeapon := false, criminalOpened := true, misdemeanourOpened := false, ended := false
    penalty := .prison 3, indictmentConfirmed := false, convicted := false, otherRestriction := false, procedureLawOtherwise := false }

/-- **The conflict, on the literal reading of čl. 46 st. 3.** The police must take the hunter's rifle now; under čl. 19 this consequence of the
proceedings begins only with a convicting judgment. Two legal orders, and neither text gives way to the other. -/
theorem conflict : GenuineConflict seizure moment := by
  refine ⟨witness, ⟨⟨⟨rfl, Or.inl rfl, rfl⟩, ?_⟩, ⟨⟨rfl, rfl, Or.inl rfl⟩, ?_⟩, ?_⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩
  · intro e he hh
    cases List.mem_singleton.1 he
    exact Bool.noConfusion (show false = true from hh)
  · intro e he hh
    cases List.mem_singleton.1 he
    exact Bool.noConfusion (show false = true from hh)
  · intro c hc
    exact absurd (hc.2 hc.1) (by decide)

/-! ## The other reading: čl. 19 completes čl. 46 st. 3

Čl. 19 presupposes a provision that ties a restriction to the opening of proceedings and says when that restriction begins. Čl. 46 st. 3 is such
a provision in nearly the same words ('u slučaju pokretanja krivičnoga … postupka') and names no moment of its own. So it may be read as giving the
consequence and its end, and čl. 19 its beginning. -/

/-- Čl. 46 st. 3 so read: in criminal proceedings alone, the taking away is due once the consequence has begun under čl. 19. -/
def seizureCompleted : Norm Case Bool :=
  { seizure with deontic := .duty fun s c => (s.misdemeanourOpened = true ∨ begun s = true) → c = true }

/-- Control: so read, the two norms never collide. -/
theorem no_collision_if_completed (s : Case) : ¬ Collide seizureCompleted moment s := by
  intro ⟨_, hb, h⟩
  have hm : s.misdemeanourOpened = false := hb.1.2.1
  refine h (begun s) ⟨?_, fun hc => hc⟩
  intro hor
  cases hor with
  | inl h' => exact absurd (hm.symm.trans h') (by decide)
  | inr h' => exact h'

/-- Control: so read, čl. 46 st. 3 still takes the rifle after a judgment that is not final. -/
theorem completed_not_empty : ∃ s, s.penalty = .prison 3 ∧ seizureCompleted.applies s ∧ begun s = true := by
  refine ⟨{ witness with convicted := true }, rfl, ⟨⟨rfl, Or.inl rfl, rfl⟩, ?_⟩, rfl⟩
  intro e he hh
  cases List.mem_singleton.1 he
  exact Bool.noConfusion (show false = true from hh)

end BihLaw.Findings.Bih3451CrossCheck
