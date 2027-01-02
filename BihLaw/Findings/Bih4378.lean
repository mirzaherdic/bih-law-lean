import BihLaw.Defeasible

/-!
# BIH-4378: the property of a beneficiary who dies without heirs, Srednjobosanski kanton

Srednjobosanski kanton, Zakon o socijalnoj zaštiti, zaštiti civilnih žrtava rata i zaštiti porodica s djecom ("SOC"):

* čl. 178 st. 1: 'Ako se i pored kriterija regulisanih članom 173. ovoga zakona bude ostvarivalo pravo, centar ima pravo na cjelokupnu korisnikovu
  imovinu nakon smrti korisnika koji nema nasljednika, ili na dio …'
* čl. 178 st. 2: 'Udjel imovine koja pripada centru ravan je visini sredstava uloženih za izdržavanje umrloga korisnika i centar ga može izdati pod zakup,
  prodati ili na drugi način staviti u promet …'
* čl. 173 st. 1: the owner of property beyond the needs of the household cannot have the rights listed there, placement among them.

FBiH Zakon o nasljeđivanju (80/14, 32/19):

* čl. 7: 'Smrću ostavitelja koji nema nasljednika ostavinu stiče općina, odnosno grad određen ovim zakonom koji time dobivaju jednak položaj kao da su
  nasljednici ostaviteljevi …'
* čl. 21 st. 1: 'Smrću ostavitelja koji nema nasljednika, nekretnine i s njima izjednačena prava prelaze na općinu, odnosno grad na čijem se području
  nalaze.'
* čl. 146 st. 6: property under a valid contract on lifelong maintenance is not part of the estate. Čl. 172 st. 1: an heir answers for the debts of the
  deceased up to the value of what was inherited.

**The reading that decides.** What is the centre's 'pravo na … imovinu'? The theorem reads it as the property itself: 'cjelokupnu korisnikovu imovinu', 'imovine koja
pripada centru', and the centre may let or sell it, which nobody does with a claim. Against it: the part is measured by the money spent, čl. 177 calls the
centre's right one 'na povrat sredstava', and čl. 173 st. 4 has the centre become heir only by a contract 'u skladu s važećim Zakonom o
nasljeđivanju'. Then the right is a claim, which the municipality pays as successor, and nothing collides (`no_collision_if_claim`). No clause decides.

St. 1 says all, st. 2 only as much as was spent. The norm below takes the smaller share, so that it claims no more than both paragraphs give; in the
witness more was spent than the property is worth, and both give the centre all of it.

**Priority.** Two legal orders and no clause by which either yields.
-/

namespace BihLaw.Findings.Bih4378

open BihLaw

/-- The death of a beneficiary of social protection. Amounts in KM. -/
structure Death where
  /-- No heir by contract, will or law (čl. 5 st. 3 of the inheritance law). -/
  noHeirs : Bool
  /-- A right under SOC was used although the beneficiary owned property that čl. 173 st. 1 excludes. -/
  rightUsedDespiteProperty : Bool
  /-- The estate is governed by the law of the Federation, and the property is real estate there (čl. 1 st. 1, 21 st. 1). -/
  realEstateInFederation : Bool
  /-- The property is the subject of a valid contract on lifelong maintenance (čl. 146 st. 6). -/
  underMaintenanceContract : Bool
  /-- Value of the property. -/
  value : Nat
  /-- Money spent on keeping the beneficiary. -/
  spent : Nat

/-- What happens after the death. -/
structure Outcome where
  /-- Value of the part of the property that belongs to the centre by the death; the rest belongs to the municipality. -/
  centreOwns : Nat
  /-- Money the successor pays to the centre. -/
  paidToCentre : Nat

def cantonal (article : String) : Source :=
  { jurisdiction := .canton "Srednjobosanski", rank := .law
    act := "Zakon o socijalnoj zaštiti, zaštiti civilnih žrtava rata i zaštiti porodica s djecom"
    gazette := "Službene novine Srednjobosanskog kantona 10/05 (prečišćeni tekst), 2/06, 3/18, 9/22, 4/23, 9/25, 1/26, 4/26", article := article }

def inheritance (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o nasljeđivanju u Federaciji Bosne i Hercegovine"
    gazette := "Službene novine Federacije BiH 80/14, 32/19 (presuda Ustavnog suda FBiH)", article := article }

/-- The centre's share: what was spent, at most the whole property (čl. 178 st. 1 and 2). -/
def share (s : Death) : Nat := min s.spent s.value

/-- SOC čl. 178 st. 1 and 2 (quoted above), read as giving the property. Conditions: a right used in spite of čl. 173, no heirs. -/
def centreTakes : Norm Death Outcome :=
  { source := cantonal "čl. 178 st. 1"
    scope := fun s => s.rightUsedDespiteProperty = true ∧ s.noHeirs = true
    deontic := .duty fun s o => o.centreOwns = share s }

/-- Čl. 7 and 21 st. 1 of the inheritance law (quoted above): the whole estate passes to the municipality, so no part of it to the centre.
Exception: čl. 146 st. 6. -/
def municipalityTakes : Norm Death Outcome :=
  { source := inheritance "čl. 7, 21 st. 1"
    scope := fun s => s.noHeirs = true ∧ s.realEstateInFederation = true
    exceptions := [ { source := inheritance "čl. 146 st. 6", holds := fun s => s.underMaintenanceContract = true } ]
    deontic := .duty fun _ o => o.centreOwns = 0 }

/-- Witness: a resident of a home, placed at the canton's expense although owning a house worth 80,000 KM, dies without heirs and without a contract with the
centre. 95,000 KM were spent on the placement. -/
def witness : Death :=
  { noHeirs := true, rightUsedDespiteProperty := true, realEstateInFederation := true, underMaintenanceContract := false
    value := 80000, spent := 95000 }

/-- In the witness čl. 178 st. 2 gives the centre the whole property, as st. 1 does. -/
theorem whole_property : share witness = witness.value := by decide

theorem municipality_applies (s : Death) (h1 : s.noHeirs = true) (h2 : s.realEstateInFederation = true)
    (h3 : s.underMaintenanceContract = false) : municipalityTakes.applies s := by
  refine ⟨⟨h1, h2⟩, ?_⟩
  intro e he
  simp only [municipalityTakes, List.mem_singleton] at he
  subst he
  simp [h3]

/-- The house belongs to the centre by the cantonal law and to the municipality where it lies by the inheritance law. -/
theorem conflict : GenuineConflict centreTakes municipalityTakes := by
  refine ⟨witness, ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩, municipality_applies _ rfl rfl rfl, ?_⟩,
    unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) (fun h => h) (fun h => h)⟩
  intro o ⟨h1, h2⟩
  have h1' : o.centreOwns = 80000 := h1
  have h2' : o.centreOwns = 0 := h2
  omega

/-! ## Controls -/

/-- The reading not taken: the centre has a claim for its share, met by property or by money. -/
def centreClaims : Norm Death Outcome :=
  { centreTakes with deontic := .duty fun s o => o.centreOwns + o.paidToCentre = share s }

/-- On that reading nothing collides: the municipality takes the house and pays the claim, as čl. 7 and 172 st. 1 have an heir do. -/
theorem no_collision_if_claim (s : Death) : ¬ Collide centreClaims municipalityTakes s :=
  fun hc => hc.2.2 ⟨0, share s⟩ ⟨Nat.zero_add _, rfl⟩

/-- Under a contract on lifelong maintenance with the centre (SOC čl. 173 st. 4) the property is not in the estate and nothing collides. -/
theorem no_collision_with_contract (s : Death) (h : s.underMaintenanceContract = true) : ¬ Collide centreTakes municipalityTakes s :=
  not_collide_of_defeated_right ⟨_, by simp [municipalityTakes]; rfl, h⟩

/-- Where nothing was spent, st. 2 leaves the centre nothing and the two laws agree. -/
theorem no_collision_if_nothing_spent (s : Death) (h : s.spent = 0) : ¬ Collide centreTakes municipalityTakes s :=
  fun hc => hc.2.2 ⟨0, 0⟩ ⟨by simp [share, h], rfl⟩

end BihLaw.Findings.Bih4378
