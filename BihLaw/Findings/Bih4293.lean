import BihLaw.Defeasible

/-!
# BIH-4293 (rejected): a full institution of social protection in Unsko-sanski kanton that turns away a person the centre refers

* Unsko-sanski kanton, Zakon o socijalnoj zaštiti, zaštiti civilnih žrtava rata i zaštiti porodice sa djecom (KZ; 9/26 – prečišćeni tekst, 13/26) čl. 127 st. 1
  tač. 3: a fine for an institution that 'ne primi osobu koju uputi centar za socijalni rad, odnosno nadležna služba za upravu'. Čl. 28: 'Pravo na smještaj u
  ustanove socijalne zaštite mogu ostvariti djeca i odrasle osobe na način i pod uvjetima predviđenim ovim i federalnim zakonom.' Čl. 43 and 75 leave to the
  institution's own act only the 'način prijema i otpusta korisnika'.
* FBiH, Zakon o osnovama socijalne zaštite … (FZ; 36/99 to 16/23) čl. 43 st. 2: 'Ustanova je dužna primiti na smještaj lice koje uputi centar za socijalni rad.'
  St. 3: 'Izuzetno od odredbe stava 2. ovog člana, ustanova može uskratiti prijem upućenog lica u slučaju popunjenosti kapaciteta, kao i u slučaju da, s obzirom
  na svoju djelatnost, nije u mogućnosti pružiti odgovarajuće usluge korisnika.'
* FBiH, Zakon o prekršajima (ZP; 63/14, 19/25) čl. 2 st. 3: 'Nema prekršaja ukoliko je isključena protivpravnost ili krivica iako postoje sva bitna obilježja
  prekršaja.' By čl. 1 it holds for misdemeanours in the whole Federation, by čl. 113 st. 2 before other laws.

**Why it is no defect** (as BIH-3994, Kanton Sarajevo). A refusal that FZ čl. 43 st. 3 allows is not unlawful, and without unlawfulness there is no
misdemeanour (ZP čl. 2 st. 3; `not_genuine`). KZ has no clause like čl. 2 of the Kanton Sarajevo law, which sends every open question to FZ; but it has no article
of its own on when an institution must admit a person, and its čl. 28 gives placement 'na način i pod uvjetima' of FZ as well, which leads to the same result
(`not_genuine_by_reference`).

This is an inference: neither provision names the penal item. Against it speaks that item 1 of the same paragraph says 'protivno odredbama ovog Zakona' and item 3
does not. Read alone, the item collides with FZ čl. 43 st. 3 (`conflict_if_item_stands_alone`).
-/

namespace BihLaw.Findings.Bih4293

open BihLaw

/-- A person referred to an institution of social protection in the canton. -/
structure Referral where
  /-- a centre for social work refers the person (FZ čl. 43 st. 2, KZ čl. 127 st. 1 tač. 3) -/
  byCentre : Bool
  /-- a competent administrative service refers the person (KZ čl. 127 st. 1 tač. 3) -/
  byService : Bool
  places : Nat
  taken : Nat
  /-- the institution can, given its activity, provide the services the person needs -/
  canServe : Bool

inductive Act where
  | takeIn
  | refuse
  deriving DecidableEq, Repr

def federal (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law
    act := "Zakon o osnovama socijalne zaštite, zaštite civilnih žrtava rata i zaštite porodice sa djecom"
    gazette := "Službene novine Federacije BiH 36/99, 54/04, 39/06, 14/09, 45/16, 40/18, 16/23", article }

def misdemeanours (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o prekršajima", gazette := "Službene novine Federacije BiH 63/14, 19/25", article }

def cantonal (article : String) : Source :=
  { jurisdiction := .canton "Unsko-sanski", rank := .law
    act := "Zakon o socijalnoj zaštiti, zaštiti civilnih žrtava rata i zaštiti porodice sa djecom"
    gazette := "Službeni glasnik Unsko-sanskog kantona 9/26 – prečišćeni tekst, 13/26", article }

/-- The two cases of FZ čl. 43 st. 3 for a person a centre refers: the places are full, or the institution cannot give suitable services. -/
def MayRefuse (s : Referral) : Prop := s.byCentre = true ∧ (s.places ≤ s.taken ∨ s.canServe = false)

/-- FZ čl. 43 st. 3 (quoted above): the institution may refuse. -/
def refusal : Norm Referral Act :=
  { source := federal "čl. 43 st. 3", scope := MayRefuse, deontic := .permission fun _ a => a = .refuse }

/-- KZ čl. 127 st. 1 tač. 3 taken alone: whoever does not admit a referred person is fined. -/
def itemAlone : Norm Referral Act :=
  { source := cantonal "čl. 127 st. 1 tač. 3", scope := fun s => s.byCentre = true ∨ s.byService = true
    deontic := .duty fun _ a => a = .takeIn }

/-- The item read with ZP čl. 2 st. 3: a refusal the law allows is not unlawful, so it is no misdemeanour. -/
def item : Norm Referral Act :=
  { itemAlone with exceptions := [{ source := misdemeanours "čl. 2 st. 3", holds := MayRefuse }] }

/-- The item read with KZ čl. 28: placement follows the conditions of FZ too, čl. 43 st. 3 among them. -/
def itemUnderReference : Norm Referral Act :=
  { itemAlone with exceptions := [{ source := cantonal "čl. 28", holds := MayRefuse }] }

/-- The rejection: where the federal law lets the institution refuse, the refusal is no misdemeanour. -/
theorem not_genuine : ¬ GenuineConflict refusal item :=
  fun ⟨_, h⟩ => not_genuine_of_defeated (Or.inr ⟨_, List.mem_singleton.mpr rfl, h.1.1.1⟩) h

/-- The same by the cantonal law's own reference to the federal conditions. -/
theorem not_genuine_by_reference : ¬ GenuineConflict refusal itemUnderReference :=
  fun ⟨_, h⟩ => not_genuine_of_defeated (Or.inr ⟨_, List.mem_singleton.mpr rfl, h.1.1.1⟩) h

/-- The item keeps its work: with a free place and suitable services the refusal is fined. -/
theorem item_still_applies (s : Referral) (hc : s.byCentre = true) (hp : s.taken < s.places) (hs : s.canServe = true) : item.applies s := by
  refine ⟨Or.inl hc, fun e he h => ?_⟩
  cases List.mem_singleton.1 he
  rcases h.2 with h | h
  · exact Nat.lt_irrefl _ (Nat.lt_of_lt_of_le hp h)
  · exact Bool.noConfusion (hs.symm.trans h)

/-! ## Control: the reading not taken -/

/-- A home with 50 places, all taken; the centre refers one more person. -/
def fullHome : Referral := { byCentre := true, byService := false, places := 50, taken := 50, canServe := true }

/-- If the penal item stood alone, the full home would be fined for what the federal law allows. -/
theorem conflict_if_item_stands_alone : GenuineConflict refusal itemAlone :=
  ⟨fullHome,
    ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, Or.inl (Nat.le_refl 50)⟩, Norm.applies_of_no_exceptions rfl (Or.inl rfl), .refuse, rfl, fun h => Act.noConfusion h⟩,
    unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) (fun h => h) (fun h => h)⟩

end BihLaw.Findings.Bih4293
