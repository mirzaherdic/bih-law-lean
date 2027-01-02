import BihLaw.Defeasible

/-!
# BIH-3994 (rejected): a full institution of social protection in Kanton Sarajevo that turns away a person the Centre refers

* Kanton Sarajevo, Zakon o socijalnoj zaštiti, zaštiti civilnih žrtava rata i zaštiti porodice sa djecom (KS; 38/14 to 13/25), čl. 173 st. 1 tač. 4: a fine for an
  institution that 'ne primi na smještaj osobu koju uputi Centar ili drugi nadležni organ'. Čl. 2: 'Na pitanja koja nisu uređena ovim zakonom primjenjuje se Federalni
  zakon.' Čl. 76 st. 1 leaves to the institution's own act only the 'način prijema i otpusta korisnika'.
* FBiH, Zakon o osnovama socijalne zaštite … (FZ; 36/99 to 16/23), čl. 43 st. 2: 'Ustanova je dužna primiti na smještaj lice koje uputi centar za socijalni rad.' St. 3:
  'Izuzetno od odredbe stava 2. ovog člana, ustanova može uskratiti prijem upućenog lica u slučaju popunjenosti kapaciteta, kao i u slučaju da, s obzirom na svoju
  djelatnost, nije u mogućnosti pružiti odgovarajuće usluge korisnika.'
* FBiH, Zakon o prekršajima (ZP; 63/14, 19/25), čl. 2 st. 3: 'Nema prekršaja ukoliko je isključena protivpravnost ili krivica iako postoje sva bitna obilježja prekršaja.'
  By čl. 1 it holds for misdemeanours in the whole Federation, by čl. 113 st. 2 before other laws.

**Why it is no defect.** The cantonal law has no article on when an institution must admit a person and when it may refuse: it only fines the refusal. That question is then
one 'koja nisu uređena ovim zakonom', and KS čl. 2 itself sends it to FZ čl. 43, st. 3 included. A refusal which that paragraph allows is not unlawful, and without
unlawfulness there is no misdemeanour (ZP čl. 2 st. 3). Either provision is enough (`not_genuine`, `not_genuine_by_misdemeanour_law`).

This is an inference: neither provision names the penal item. Against it speaks that items 1 and 9 of the same paragraph say 'protivno odredbama ovog zakona' and 'protivno
zakonu', and item 4 does not. Read alone, the item collides with FZ čl. 43 st. 3 (`conflict_if_item_stands_alone`).
-/

namespace BihLaw.Findings.Bih3994

open BihLaw

/-- A person referred to an institution of social protection in Kanton Sarajevo. -/
structure Referral where
  /-- a centre for social work refers the person (FZ čl. 42, 43; KS 'Centar') -/
  byCentre : Bool
  /-- another competent body refers the person (KS čl. 173 st. 1 tač. 4) -/
  byOtherBody : Bool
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
  { jurisdiction := .canton "Sarajevo", rank := .law
    act := "Zakon o socijalnoj zaštiti, zaštiti civilnih žrtava rata i zaštiti porodice sa djecom"
    gazette := "Službene novine Kantona Sarajevo 38/14 (prečišćeni tekst), 38/16, 44/17, 28/18, 52/21, 40/22, 13/25", article }

/-- The two cases of FZ čl. 43 st. 3 for a person a centre refers: the places are full, or the institution cannot give suitable services. -/
def MayRefuse (s : Referral) : Prop := s.byCentre = true ∧ (s.places ≤ s.taken ∨ s.canServe = false)

/-- FZ čl. 43 st. 3 (quoted above): the institution may refuse. -/
def refusal : Norm Referral Act :=
  { source := federal "čl. 43 st. 3", scope := MayRefuse, deontic := .permission fun _ a => a = .refuse }

/-- KS čl. 173 st. 1 tač. 4 taken alone: whoever does not admit a referred person is fined. -/
def itemAlone : Norm Referral Act :=
  { source := cantonal "čl. 173 st. 1 tač. 4", scope := fun s => s.byCentre = true ∨ s.byOtherBody = true
    deontic := .duty fun _ a => a = .takeIn }

/-- The item read with KS čl. 2: when an institution may refuse is not regulated by the cantonal law, so FZ čl. 43 st. 3 applies. -/
def item : Norm Referral Act :=
  { itemAlone with exceptions := [{ source := cantonal "čl. 2", holds := MayRefuse }] }

/-- The item read with ZP čl. 2 st. 3: a refusal the law allows is not unlawful, so it is no misdemeanour. -/
def itemUnderMisdemeanourLaw : Norm Referral Act :=
  { itemAlone with exceptions := [{ source := misdemeanours "čl. 2 st. 3", holds := MayRefuse }] }

/-- The rejection: where the federal law lets the institution refuse, the cantonal item does not reach the refusal. -/
theorem not_genuine : ¬ GenuineConflict refusal item :=
  fun ⟨_, h⟩ => not_genuine_of_defeated (Or.inr ⟨_, List.mem_singleton.mpr rfl, h.1.1.1⟩) h

/-- The same by the misdemeanour law alone. -/
theorem not_genuine_by_misdemeanour_law : ¬ GenuineConflict refusal itemUnderMisdemeanourLaw :=
  fun ⟨_, h⟩ => not_genuine_of_defeated (Or.inr ⟨_, List.mem_singleton.mpr rfl, h.1.1.1⟩) h

/-- The item keeps its work: with a free place and suitable services the refusal is fined. -/
theorem item_still_applies (s : Referral) (hc : s.byCentre = true) (hp : s.taken < s.places) (hs : s.canServe = true) : item.applies s := by
  refine ⟨Or.inl hc, fun e he h => ?_⟩
  cases List.mem_singleton.1 he
  rcases h.2 with h | h
  · exact Nat.lt_irrefl _ (Nat.lt_of_lt_of_le hp h)
  · exact Bool.noConfusion (hs.symm.trans h)

/-! ## Control: the reading not taken -/

/-- A home with 50 places, all taken; the Centre refers one more person. -/
def fullHome : Referral := { byCentre := true, byOtherBody := false, places := 50, taken := 50, canServe := true }

/-- If the penal item stood alone, without KS čl. 2 and ZP čl. 2 st. 3, the full home would be fined for what the federal law allows. -/
theorem conflict_if_item_stands_alone : GenuineConflict refusal itemAlone :=
  ⟨fullHome,
    ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, Or.inl (Nat.le_refl 50)⟩, Norm.applies_of_no_exceptions rfl (Or.inl rfl), .refuse, rfl, fun h => Act.noConfusion h⟩,
    unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) (fun h => h) (fun h => h)⟩

end BihLaw.Findings.Bih3994
