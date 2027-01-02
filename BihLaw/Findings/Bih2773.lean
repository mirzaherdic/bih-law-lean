import BihLaw.Defeasible

/-!
# BIH-2773: who prescribes the form of the animal passport, FBiH Zakon o veterinarstvu: the federal minister (čl. 52 st. 4) or the Veterinary Chamber (čl. 54 st. 6)

Formalized in MH-1991. Službene novine Federacije BiH 46/00, not amended (`meta.json`).

**The text.**
* čl. 51 st. 1: the keeper must have 'pasoš za životinje (u daljem tekstu: pasoš)'; st. 3: it is a public document with data on the keeper and the animal.
* čl. 52 st. 4: 'Obrazac pasoša, način postupanja sa izdatim pasošima, te sadržaj, oblik i način vođenja registra i ostale dokumentacije o izdatim pasošima, kao i visinu naknada za izdate pasoše
  propisuje federalni ministar.'
* čl. 54 st. 5: for the animals čl. 51 names no certificate is issued at loading, 'već se na pasošu iz člana 51. stav 1. ovog zakona potvrđuje da je izvršen obavezni veterinarsko-zdravstveni pregled pri utovaru'.
* čl. 54 st. 6: 'Oblik i sadržaj prijave iz st. 2. i 3. potvrde i pasoša iz stava 5. ovog člana propisuje Veterinarska komora Federacije …'.

**Modelling choices.**
* One paper: čl. 54 st. 5 names the passport 'iz člana 51. stav 1.', the one čl. 52 regulates. The 'obrazac' of a document is its form and content, so the two provisions give one matter to two bodies.
* Situation: a matter to be prescribed. Conduct: the body that prescribes it. Each provision is read as giving the matter to the body it names and to no other, as in BIH-0267 and BIH-1194: this is an inference.
* **Priority.** One act, no clause. Compared whole the conditions cross (the minister also has the register and the charges, the Chamber the report and the certificate); compared by the passport form alone they
  are equal (`conflict_passport_form_alone`). Neither is the special rule.
* **The other readings**, each a control below: st. 6 means only the entry made on the passport at loading; st. 6 covers only the passports of animals that are loaded; the two bodies may prescribe the same text.
-/

namespace BihLaw.Findings.Bih2773

/-- What is to be prescribed. -/
inductive Matter where
  /-- the form of a passport; `loaded`: of an animal carried by vehicle, so examined at loading (čl. 54 st. 1), and not one moved on foot -/
  | passportForm (loaded : Bool)
  /-- the entry on the passport that confirms the examination at loading (čl. 54 st. 5) -/
  | loadingEntry
  /-- the handling of issued passports, čl. 52 st. 4 -/
  | handling
  /-- the register and other records of issued passports, čl. 52 st. 4 -/
  | register
  /-- the charges for issued passports, čl. 52 st. 4 -/
  | charges
  /-- the report of loading or unloading, čl. 54 st. 2, 3 -/
  | report
  /-- the veterinary certificate of a consignment, čl. 54 st. 4 -/
  | certificate
  deriving DecidableEq, Repr

inductive Body where
  | federalMinister
  | veterinaryChamber
  deriving DecidableEq, Repr

def src (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o veterinarstvu", gazette := "Službene novine Federacije BiH 46/00", article }

def PassportForm (s : Matter) : Prop := ∃ l, s = .passportForm l

/-- čl. 52 st. 4 (quoted above). Matters encoded: the passport form, the handling, the register and records, the charges. Compliant: the federal minister prescribes it. -/
def minister : Norm Matter Body :=
  { source := src "čl. 52 st. 4"
    scope := fun s => PassportForm s ∨ s = .handling ∨ s = .register ∨ s = .charges
    deontic := .duty fun _ c => c = .federalMinister }

/-- čl. 54 st. 6 with st. 2 to 5 (quoted above). Matters encoded: the report, the certificate, the passport of st. 5. Compliant: the Veterinary Chamber prescribes it. -/
def chamber : Norm Matter Body :=
  { source := src "čl. 54 st. 6"
    scope := fun s => PassportForm s ∨ s = .report ∨ s = .certificate
    deontic := .duty fun _ c => c = .veterinaryChamber }

/-- The form of the passport of a cow that is to be carried by lorry. -/
def witness : Matter := .passportForm true

theorem clash (s : Matter) : Deontic.Clash minister.deontic chamber.deontic s :=
  fun _ ⟨h₁, h₂⟩ => Body.noConfusion (h₁.symm.trans h₂)

/-- The witness in words: the form of the passport a cow needs to be carried by lorry is to be laid down. Čl. 52 st. 4 gives it to the federal minister; the same passport is the one of čl. 54 st. 5, whose
form and content st. 6 gives to the Veterinary Chamber. One act, no clause on priority, and the conditions cross: the conflict is genuine. -/
theorem conflict : GenuineConflict minister chamber :=
  ⟨witness, ⟨Norm.applies_of_no_exceptions rfl (Or.inl ⟨true, rfl⟩), Norm.applies_of_no_exceptions rfl (Or.inl ⟨true, rfl⟩), clash _⟩,
    unsettled_within_act_of_incomparable rfl
      (not_moreSpecific_of (t := .register) (Or.inr (Or.inr (Or.inl rfl))) (by
        rintro (⟨_, h⟩ | h | h) <;> cases h))
      (not_moreSpecific_of (t := .report) (Or.inr (Or.inl rfl)) (by
        rintro (⟨_, h⟩ | h | h | h) <;> cases h))
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-- Compared by the passport form alone the two have the same conditions, and the conflict is as genuine. -/
theorem conflict_passport_form_alone :
    GenuineConflict { minister with scope := PassportForm } { chamber with scope := PassportForm } :=
  ⟨witness, ⟨Norm.applies_of_no_exceptions rfl ⟨true, rfl⟩, Norm.applies_of_no_exceptions rfl ⟨true, rfl⟩, clash _⟩,
    unsettled_within_act rfl rfl (fun _ => Iff.rfl) (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-! ## Controls: the readings not taken -/

/-- St. 6 if 'pasoša iz stava 5.' meant only the entry made on it at loading. -/
def chamberEntry : Norm Matter Body :=
  { chamber with scope := fun s => s = .loadingEntry ∨ s = .report ∨ s = .certificate }

/-- Then the Chamber words the entry, the minister the form, and nothing collides. -/
theorem no_collision_if_entry_only (s : Matter) : ¬ Collide minister chamberEntry s := by
  rintro ⟨⟨h₁, _⟩, ⟨h₂, _⟩, _⟩
  rcases h₂ with rfl | rfl | rfl <;> rcases h₁ with ⟨_, h⟩ | h | h | h <;> cases h

/-- St. 6 on the passport alone, if it covered only animals that are loaded. -/
def chamberLoaded : Norm Matter Body := { chamber with scope := fun s => s = .passportForm true }

/-- Then, compared by the passport form, it would be the special rule and prevail: loaded animals would have the Chamber's form, those on foot the minister's. Not taken: one and the same passport serves both
(čl. 51 st. 1, 2), so there are not two forms to divide. -/
theorem settled_if_loaded_only : Settled chamberLoaded { minister with scope := PassportForm } :=
  settled_specialis_within_act rfl rfl rfl
    ⟨fun _ h => ⟨true, h⟩, .passportForm false, ⟨false, rfl⟩, fun h => by cases h⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- If both bodies lay down the same text, the veterinary organization that fills it in honours both. The clash is over who decides. -/
theorem no_clash_for_the_issuer (ministersForm chambersForm : Nat) (h : ministersForm = chambersForm) :
    ∃ used, used = ministersForm ∧ used = chambersForm :=
  ⟨ministersForm, rfl, h⟩

end BihLaw.Findings.Bih2773
