import BihLaw.Patterns.Numeric

/-!
# BIH-4068 (rejected): a minor misdemeanour under the RS weapons law: the police must seize the weapon (čl. 54 st. 1 tač. 8) vs they may (čl. 54 st. 3)

Formalized in MH-3549. Zakon o oružju i municiji, Službeni glasnik Republike Srpske 26/16, 18/17, 31/18, 58/19, 86/24, 62/25, 67/26; čl. 54 was written anew by 58/19 and changed by 67/26. Transliterated:
* čl. 54 st. 1: 'Nadležna policijska uprava će oduzeti oružje, municiju i isprave o oružju fizičkom licu: 1) ako nabavi oružje suprotno članu 11. stav 1. …, 2) ako prestane da ispunjava neki od uslova iz člana 11. stav 3. t. 2), 3)
  i 5) …, … i 8) ako ne postupa u skladu sa drugim odredbama ovog zakona.'
* st. 2: 'će oduzeti' from whoever committed a misdemeanour by using a weapon or seriously threatening to.
* st. 3: 'može oduzeti oružje … fizičkom licu koje je učinilo prekršaj protiv javnog reda i mira sa obilježjem nasilja, prekršaj propisan ovim zakonom ili prekršaj sa obilježjima nasilja propisan drugim zakonom.'
* čl. 11 st. 3 tač. 5: the condition that in the last two years the person was not punished for 'prekršaj propisan ovim zakonom za koji je propisano obavezno izricanje zaštitne mjere'.
* čl. 72 st. 2: for st. 1 tač. 3 to 6 (tač. 5: a move not reported) the protective measure of seizure 'se ne izriče'; čl. 71 st. 2 the same for its tač. 1 and 2.

**St. 3 is the exception to tač. 8 for misdemeanours, and prevails** (`settled`). Every misdemeanour under this law is a breach of one of its provisions. What tač. 1 to 7 and st. 2 take is seized under them
(`others_cover_the_rest`); all that is left of 'prekršaj propisan ovim zakonom' is a case of tač. 8. If the seizure were ordered there too, these words of st. 3 would never do anything (`never_usable_otherwise`). Read as the exception,
tač. 8 keeps the breaches no penal item names, such as a hunter who carries a licensed rifle without the licence on them (čl. 45 st. 1; čl. 70 st. 1 tač. 7 fines only pistols and revolvers) (`item_8_keeps_a_use`).
The act grades the seizure itself: whoever was punished for a misdemeanour with an obligatory measure loses a condition of čl. 11 and must be dispossessed (tač. 2); were every misdemeanour enough under tač. 8, tač. 2 would have no
need to pick these out. This is an inference: st. 1 has no 'osim'. As BIH-2746.

**Controls.** St. 3 taken whole, with its misdemeanours of other laws, crosses with tač. 8 and would collide (`conflict_if_compared_whole`). If 'može' only gave the power and no leave to refrain (as in BIH-2737), nothing would collide
either (`no_collision_if_power_only`): that reading also rejects the candidate, with the other result for the owner.
-/

namespace BihLaw.Findings.Bih4068

open BihLaw BihLaw.Patterns

/-- How the person stands to the provisions of this law. -/
inductive Breach where
  | none
  /-- a case of st. 1 tač. 1 or 3 to 7, or of tač. 2 by another condition than the punishment -/
  | named
  /-- does not act in accordance with another provision; `fined`: the breach is a misdemeanour of čl. 70 to 72 -/
  | other (fined : Bool)
  deriving DecidableEq, Repr

/-- A natural person who holds a weapon. -/
structure Case where
  breach : Breach
  /-- The breach named in tač. 1 to 7 is a misdemeanour too. -/
  namedFined : Bool
  /-- Punished in the last two years for a misdemeanour with an obligatory measure: the condition of čl. 11 st. 3 tač. 5 is lost (st. 1 tač. 2). -/
  conditionLost : Bool
  /-- A misdemeanour committed by using a weapon or a serious threat to use one (st. 2). -/
  byWeapon : Bool
  /-- A misdemeanour with features of violence, against public order or under another law (st. 3). -/
  violent : Bool
  deriving DecidableEq, Repr

/-- true: the police seize the weapon, ammunition and papers. -/
abbrev Seizes := Bool

def law (article : String) : Source :=
  { jurisdiction := .rs, rank := .law, act := "Закон о оружју и муницији",
    gazette := "Službeni glasnik Republike Srpske 26/16, 18/17, 31/18, 58/19, 86/24 (odluka Ustavnog suda), 62/25, 67/26", article }

/-- 'prekršaj propisan ovim zakonom' -/
def OwnMisdemeanour (s : Case) : Prop := s.breach = .other true ∨ (s.breach = .named ∧ s.namedFined = true)

/-- St. 1 tač. 1 to 7: seizure. -/
def namedGrounds : Norm Case Seizes :=
  { source := law "čl. 54 st. 1 tač. 1 do 7", scope := fun s => s.breach = .named ∨ s.conditionLost = true, deontic := .duty fun _ c => c = true }

/-- St. 2: seizure. -/
def weaponUsed : Norm Case Seizes :=
  { source := law "čl. 54 st. 2", scope := fun s => s.byWeapon = true, deontic := .duty fun _ c => c = true }

/-- St. 1 tač. 8: does not act in accordance with other provisions of this law. Seizure. -/
def item8 : Norm Case Seizes :=
  { source := law "čl. 54 st. 1 tač. 8", scope := fun s => ∃ f, s.breach = .other f, deontic := .duty fun _ c => c = true }

/-- St. 3 as worded, for 'prekršaj propisan ovim zakonom' alone: the police may seize or not. -/
def mayAsWorded : Norm Case Seizes :=
  { source := law "čl. 54 st. 3", scope := OwnMisdemeanour, deontic := .permission fun _ _ => True }

/-- The same words where no other ground of čl. 54 orders the seizure. -/
def may : Norm Case Seizes :=
  { mayAsWorded with scope := fun s => OwnMisdemeanour s ∧ ¬ namedGrounds.scope s ∧ ¬ weaponUsed.scope s }

/-- A hunter who moved and did not report the new residence within 15 days (čl. 39, čl. 72 st. 1 tač. 5). -/
def moved : Case := { breach := .other true, namedFined := false, conditionLost := false, byWeapon := false, violent := false }

/-- A hunter who carries a licensed rifle and left the licence at home (čl. 45 st. 1): no penal item. -/
def licenceAtHome : Case := { moved with breach := .other false }

theorem others_cover_the_rest (s : Case) (h : mayAsWorded.scope s) : may.scope s ∨ namedGrounds.scope s ∨ weaponUsed.scope s := by
  by_cases h1 : namedGrounds.scope s
  · exact Or.inr (Or.inl h1)
  · by_cases h2 : weaponUsed.scope s
    · exact Or.inr (Or.inr h2)
    · exact Or.inl ⟨h, h1, h2⟩

theorem within_item8 (s : Case) (h : may.scope s) : item8.scope s :=
  h.1.elim (fun h1 => ⟨true, h1⟩) (fun h1 => absurd (Or.inl h1.1) h.2.1)

theorem narrower : MoreSpecific may item8 :=
  ⟨within_item8, licenceAtHome, ⟨false, rfl⟩, fun h => h.1.elim (fun h1 => by simp [licenceAtHome, moved] at h1) (fun h1 => by simp [licenceAtHome, moved] at h1)⟩

/-- **The police may seize the weapon and need not**: one act, the narrower rule, no clause the other way. -/
theorem settled : Settled may item8 :=
  settled_specialis_within_act rfl rfl rfl narrower (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- **BIH-4068 is no genuine conflict.** -/
theorem not_genuine : ¬ GenuineConflict may item8 :=
  fun ⟨_, h⟩ => not_genuine_of_settled (Or.inl settled) h

theorem moved_in_scope : may.scope moved := ⟨Or.inl rfl, by simp [namedGrounds, moved], by simp [weaponUsed, moved]⟩

/-- Wherever these words of st. 3 add something, tač. 8 without an exception would order the seizure. -/
theorem never_usable_otherwise (s : Case) (h : may.applies s) : Collide may item8 s :=
  ⟨h, Norm.applies_of_no_exceptions rfl (within_item8 s h.1), false, trivial, fun h => Bool.noConfusion h⟩

theorem item_8_keeps_a_use : item8.applies licenceAtHome ∧ ¬ mayAsWorded.scope licenceAtHome :=
  ⟨Norm.applies_of_no_exceptions rfl ⟨false, rfl⟩, by simp [mayAsWorded, OwnMisdemeanour, licenceAtHome, moved]⟩

/-! ## Controls -/

/-- St. 3 with all three kinds of misdemeanour. -/
def mayWhole : Norm Case Seizes := { mayAsWorded with scope := fun s => OwnMisdemeanour s ∨ s.violent = true }

/-- Control, the reading not taken: st. 3 compared whole. The conditions cross (a violent misdemeanour under another law; the licence left at home). -/
theorem conflict_if_compared_whole : GenuineConflict mayWhole item8 :=
  genuine_of_one_act (s := moved)
    ⟨Norm.applies_of_no_exceptions rfl (Or.inl (Or.inl rfl)), Norm.applies_of_no_exceptions rfl ⟨true, rfl⟩, false, trivial, fun h => Bool.noConfusion h⟩ rfl
    (t₁ := { moved with breach := .none, violent := true }) (t₂ := licenceAtHome)
    (Or.inr rfl) (fun ⟨_, h⟩ => Breach.noConfusion h) ⟨false, rfl⟩ (by simp [mayWhole, mayAsWorded, OwnMisdemeanour, licenceAtHome, moved])
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- St. 3 as a bare power to seize. -/
def powerOnly : Norm Case Seizes := { mayWhole with deontic := .permission fun _ c => c = true }

theorem no_collision_if_power_only (s : Case) : ¬ Collide powerOnly item8 s :=
  fun ⟨_, _, _, h, hn⟩ => hn h

end BihLaw.Findings.Bih4068
