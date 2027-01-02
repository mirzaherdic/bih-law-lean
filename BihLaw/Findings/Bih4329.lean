import BihLaw.Defeasible

/-!
# BIH-4329: cash aid for an unemployed mother who moved to Zeničko-dobojski kanton less than six months ago

* FBiH, Zakon o materijalnoj podršci porodicama s djecom u Federaciji Bosne i Hercegovine (ZMP; 52/22, 58/24), čl. 9 st. 1: 'Prava iz ovog zakona pod uslovima utvrđenim ovim zakonom
  ostvaruje lice koje je državljanin Bosne i Hercegovine i koje ima prebivalište na teritoriji Federacije.' Čl. 17 st. 1: the aid belongs to the 'porodilja koja nije u radnom odnosu … pod
  uslovima propisanim ovim zakonom'. Čl. 18: if she 'je prijavljen[a] na evidenciji nadležne službe za zapošljavanje ili se nalazi na redovnom školovanju, odnosno ukoliko se na evidenciji
  Porezne uprave ne vodi kao zaposleno lice'. Čl. 10 st. 3 lets cantons add 'druga dodatna prava'. Čl. 22 st. 2: the body of her residence decides; čl. 29 st. 2: the cantons pay.
* Zeničko-dobojski kanton, Zakon o socijalnoj zaštiti, zaštiti civilnih žrtava rata i zaštiti porodice sa djecom (ZDK; 4/25), čl. 106 st. 2: the aid 'ostvaruje žena-majka koja ima
  prebivalište na području Kantona u periodu od 6 mjeseci prije podnošenja zahtjeva, ukoliko …' (the words of ZMP čl. 18 follow).

**Readings taken.**

* The aid of ZDK čl. 106 is the federal right in the canton's amount, not another right beside it: the same beneficiary and conditions, one aid only (čl. 97 st. 1 c, 127 st. 1 i), and the
  federal amount when funds run short (čl. 106 st. 6). Otherwise nothing collides (`no_collision_if_separate_right`).
* ZDK čl. 106 st. 2 asks for residence through the six months, not at some time in them (`no_collision_if_any_time`).
* ZMP fixes the conditions itself ('pod uslovima utvrđenim ovim zakonom'), so the canton may not add one. 'U skladu s ovim zakonom i kantonalnim propisima' (čl. 22 st. 2) is about the body that
  decides. If it let the canton add conditions, nothing would collide (`no_collision_if_canton_may_add`).

**Priority.** Two legal orders; neither norm gives way to the other.
-/

namespace BihLaw.Findings.Bih4329

open BihLaw

/-- A mother who asks for the aid in Zeničko-dobojski kanton within twelve months of the birth. -/
structure Mother where
  citizenOfBiH : Bool
  residesInFederation : Bool
  /-- resides in the canton on the day of the request -/
  residesInCanton : Bool
  /-- days of unbroken residence in the canton up to the request -/
  daysInCanton : Nat
  employed : Bool
  /-- on the record of the employment service -/
  registered : Bool
  /-- in regular schooling -/
  inSchooling : Bool
  /-- recorded as employed by the Tax Administration -/
  taxRecordEmployed : Bool

/-- What the body of her residence gives her: the federal right, and an aid of the canton's own if there is one. -/
structure Decision where
  federalRight : Bool
  ownCantonalAid : Bool

def familyLaw (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o materijalnoj podršci porodicama s djecom u Federaciji Bosne i Hercegovine"
    gazette := "Službene novine Federacije BiH 52/22, 58/24", article }

def cantonal (article : String) : Source :=
  { jurisdiction := .canton "Zeničko-dobojski", rank := .law
    act := "Zakon o socijalnoj zaštiti, zaštiti civilnih žrtava rata i zaštiti porodice sa djecom"
    gazette := "Službene novine Zeničko-dobojskog kantona 4/25 – prečišćeni tekst (13/07, 13/11, 14/12, 3/15, 2/16, 3/17, 16/22, 8/24)", article }

/-- ZMP čl. 18, repeated in ZDK čl. 106 st. 2: one of three. -/
def Status (m : Mother) : Prop := m.registered = true ∨ m.inSchooling = true ∨ m.taxRecordEmployed = false

/-- Six months, counted here as 180 days; the witness is far from the line. -/
def sixMonths : Nat := 180

/-- ZMP čl. 9 st. 1, 17 st. 1, 18 (quoted above), for a mother whose body of residence is in the canton (čl. 22 st. 2). -/
def federalAid : Norm Mother Decision :=
  { source := familyLaw "čl. 9 st. 1, čl. 17 st. 1, čl. 18"
    scope := fun m => m.citizenOfBiH = true ∧ m.residesInFederation = true ∧ m.residesInCanton = true ∧ m.employed = false ∧ Status m
    deontic := .permission fun _ d => d.federalRight = true }

/-- ZDK čl. 106 st. 1, 2: an aid `grants` for a mother without employment only on the residence condition `resident` and with the status. -/
def cantonalWith (resident : Mother → Prop) (grants : Decision → Prop) : Norm Mother Decision :=
  { source := cantonal "čl. 106 st. 1, 2", scope := fun m => m.employed = false
    deontic := .duty fun m d => grants d → resident m ∧ Status m }

/-- The reading taken. -/
def cantonalAid : Norm Mother Decision :=
  cantonalWith (fun m => m.residesInCanton = true ∧ sixMonths ≤ m.daysInCanton) fun d => d.federalRight = true

/-- A citizen without employment, on the record of the employment service, who moved from Tuzla to Zenica three months before the birth and asks for the aid ten days after it. -/
def newcomer : Mother :=
  { citizenOfBiH := true, residesInFederation := true, residesInCanton := true, daysInCanton := 100, employed := false, registered := true
    inSchooling := false, taxRecordEmployed := false }

/-- She is a citizen with residence in the Federation, not employed and registered: the federal law gives her the aid. She has lived in the canton for 100 days: the cantonal law does not. -/
theorem conflict : GenuineConflict federalAid cantonalAid :=
  ⟨newcomer,
    ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl, rfl, Or.inl rfl⟩, Norm.applies_of_no_exceptions rfl rfl,
      ⟨true, false⟩, rfl, fun h => absurd (h rfl).1.2 (by decide)⟩,
    unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) (fun h => h) (fun h => h)⟩

/-! ## Controls -/

/-- If ZDK čl. 106 governed only an aid of the canton's own, she would have the federal right beside it. -/
theorem no_collision_if_separate_right (resident : Mother → Prop) (m : Mother) :
    ¬ GenuineConflictAt { federalAid with deontic := .duty fun _ d => d.federalRight = true } (cantonalWith resident fun d => d.ownCantonalAid = true) m :=
  fun h => h.1.2.2 ⟨true, false⟩ ⟨rfl, fun h' => Bool.noConfusion h'⟩

/-- If residence at some time within the six months were enough, every mother who resides in the canton on the day of the request would meet it. -/
theorem no_collision_if_any_time (m : Mother) :
    ¬ Collide federalAid (cantonalWith (fun m => m.residesInCanton = true ∨ 0 < m.daysInCanton) fun d => d.federalRight = true) m :=
  fun ⟨ha, _, _, _, hn⟩ => hn fun _ => ⟨Or.inl ha.1.2.2.1, ha.1.2.2.2.2⟩

/-- If 'u skladu s … kantonalnim propisima' (ZMP čl. 22 st. 2) let the canton add conditions, a mother who does not meet them would be outside the federal right. -/
theorem no_collision_if_canton_may_add (m : Mother) :
    ¬ Collide { federalAid with exceptions := [{ source := familyLaw "čl. 22 st. 2", holds := fun m => ¬ (m.residesInCanton = true ∧ sixMonths ≤ m.daysInCanton) }] }
      cantonalAid m :=
  fun ⟨ha, _, _, _, hn⟩ => hn fun _ => ⟨Classical.not_not.1 (ha.2 _ (List.mem_singleton.2 rfl)), ha.1.2.2.2.2⟩

/-- After six months of residence nothing collides. -/
theorem no_collision_after_six_months (m : Mother) (h : sixMonths ≤ m.daysInCanton) : ¬ Collide federalAid cantonalAid m :=
  fun ⟨ha, _, _, _, hn⟩ => hn fun _ => ⟨⟨ha.1.2.2.1, h⟩, ha.1.2.2.2.2⟩

end BihLaw.Findings.Bih4329
