import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-2250: forging a bill of exchange or a cheque to put it into circulation: one to ten years (čl. 256 st. 1) vs three months to five years (čl. 373 st. 2). Rejected: čl. 256 is special

Krivični zakon Federacije Bosne i Hercegovine (Službene novine Federacije BiH 36/03, 37/03 (ispr.), 21/04 (ispr.), 69/04, 18/05, 42/10, 42/11, 59/14, 76/14, 46/16, 75/17, 31/23, 58/25;
36/03 with every amending act applied in corpus/, no official consolidated text). Formalized in MH-1997.

The law: 'Ko izradi lažne vrijednosne papire s ciljem da ih stavi u opticaj kao prave, ili ko preinači takve prave vrijednosne papire s ciljem da ih stavi u opticaj, ili ko
pribavlja lažne vrijednosne papire s ciljem da ih stavi u opticaj kao prave, kaznit će se kaznom zatvora od jedne do deset godina.' (čl. 256 st. 1). 'Ko izradi lažnu ispravu ili
preinači pravu ispravu s ciljem da se takva isprava upotrijebi kao prava, ili ko lažnu ili preinačenu ispravu upotrijebi kao pravu ili je nabavi radi upotrebe, kaznit će se
novčanom kaznom ili kaznom zatvora do tri godine.' (čl. 373 st. 1); 'Ko krivično djelo iz stava 1. ovog člana učini u pogledu javne isprave, oporuke, mjenice, čeka, javne ili
službene knjige ili druge knjige koja se po zakonu mora voditi, kaznit će se kaznom zatvora od tri mjeseca do pet godina.' (čl. 373 st. 2).

Modelling choices.
* Is a bill or a cheque a security? The act does not say. `wide` is that reading: true if they are. Taken: true, from the general sense of the word (Zakon o obligacionim
  odnosima čl. 234, 236; Zakon o notarima čl. 112: 'mjenice, čekove, javne obveznice i druge vrijednosne papire'). `settled` holds on both readings.
* A security is a document: 'pismena isprava' (Zakon o obligacionim odnosima čl. 234), and čl. 2 st. 32 of the KZ calls any object fit to prove a legally relevant fact an
  'isprava'. The aim of putting it into circulation is one aim of using it as genuine. So every case of čl. 256 st. 1 is a case of čl. 373 st. 1.
* St. 2 of čl. 373 is no offence of its own: it grades 'krivično djelo iz stava 1.' by the kind of document. So čl. 373 is one rule with a band that depends on the document, and
  čl. 256, strictly narrower than st. 1, displaces it (as in BIH-2244, BIH-2256, BIH-2261).
* Not taken: st. 2 compared alone (`conflict_if_st2_alone`); st. 2 as the rule that takes bills and cheques out of čl. 256 (`no_collision_if_st2_takes_them`).
* Conduct: the punishment for the act, a fine or prison in months. A band is read as in BIH-0096: a permission to impose any punishment within it and a duty to stay within it
  (čl. 49 st. 1). Both directions are compared.
* Mitigation (čl. 50, 51) lowers floors and never lifts a ceiling, so it does not touch seven years; for the six months the witness has no mitigating circumstances.
-/

namespace BihLaw.Findings.Bih2250

def kzSource (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Krivični zakon Federacije Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 36/03, 37/03 (ispr.), 21/04 (ispr.), 69/04, 18/05, 42/10, 42/11, 59/14, 76/14, 46/16, 75/17, 31/23, 58/25", article }

/-- The forged document. -/
inductive Document where
  | bill
  | cheque
  /-- A share, a bond or another security that čl. 373 st. 2 does not name. -/
  | otherSecurity
  /-- A public document, a will, or a public, official or other compulsory book (čl. 373 st. 2). -/
  | otherNamed
  | plain
  deriving DecidableEq

/-- What is done with it. -/
inductive Act where
  | makes
  | alters
  | acquires
  /-- Uses it as genuine: čl. 373 st. 1 only. -/
  | uses
  deriving DecidableEq

/-- The aim. -/
inductive Aim where
  | circulation
  /-- Another use as genuine, for example as proof in a lawsuit. -/
  | otherUse
  | none
  deriving DecidableEq

structure Case where
  document : Document
  act : Act
  aim : Aim
  deriving DecidableEq

/-- A punishment: a fine, or prison in months. -/
inductive Punishment where
  | fine
  | prison (months : Nat)

/-- 'Vrijednosni papiri': with or without bills and cheques. -/
def Security (wide : Bool) (d : Document) : Prop :=
  d = .otherSecurity ∨ (wide = true ∧ (d = .bill ∨ d = .cheque))

/-- Čl. 256 st. 1: makes, alters or acquires a forged security with the aim of putting it into circulation. -/
def ForgesSecurity (wide : Bool) (s : Case) : Prop :=
  Security wide s.document ∧ s.act ≠ .uses ∧ s.aim = .circulation

/-- Čl. 373 st. 1: makes, alters or acquires a forged document to have it used as genuine, or uses it. -/
def ForgesDocument (s : Case) : Prop := s.act = .uses ∨ s.aim ≠ .none

/-- The documents čl. 373 st. 2 names. -/
def Named (d : Document) : Prop := d = .bill ∨ d = .cheque ∨ d = .otherNamed

instance (d : Document) : Decidable (Named d) := inferInstanceAs (Decidable (_ ∨ _ ∨ _))

/-- Čl. 256 st. 1: one to ten years. -/
def band256 : Punishment → Prop
  | .fine => False
  | .prison m => 12 ≤ m ∧ m ≤ 120

/-- Čl. 373 st. 2: three months to five years. -/
def band373Named : Punishment → Prop
  | .fine => False
  | .prison m => 3 ≤ m ∧ m ≤ 60

/-- Čl. 373 st. 1: a fine or up to three years. -/
def band373Basic : Punishment → Prop
  | .fine => True
  | .prison m => m ≤ 36

/-- The band of čl. 373 by the document: st. 2 or st. 1. -/
def band373 (d : Document) (p : Punishment) : Prop :=
  if Named d then band373Named p else band373Basic p

/-- Čl. 256 st. 1: the court may impose any punishment in the band. -/
def securityMay (wide : Bool) : Norm Case Punishment :=
  { source := kzSource "čl. 256 st. 1", scope := ForgesSecurity wide, deontic := .permission fun _ p => band256 p }

/-- Čl. 256 st. 1: the court must stay within the band. -/
def securityMust (wide : Bool) : Norm Case Punishment :=
  { source := kzSource "čl. 256 st. 1", scope := ForgesSecurity wide, deontic := .duty fun _ p => band256 p }

/-- Čl. 373 st. 1, 2: the court may impose any punishment in the band for the document. -/
def documentMay : Norm Case Punishment :=
  { source := kzSource "čl. 373 st. 1, 2", scope := ForgesDocument, deontic := .permission fun s p => band373 s.document p }

/-- Čl. 373 st. 1, 2: the court must stay within the band for the document. -/
def documentMust : Norm Case Punishment :=
  { source := kzSource "čl. 373 st. 1, 2", scope := ForgesDocument, deontic := .duty fun s p => band373 s.document p }

/-- Witness: a person makes a false bill of exchange to pass it on as payment. -/
def witness : Case := { document := .bill, act := .makes, aim := .circulation }

/-- A false bill made only to prove a debt in a lawsuit: čl. 373 st. 2 only, so its words 'mjenice, čeka' keep a use of their own beside čl. 256. -/
def asProof : Case := { witness with aim := .otherUse }

/-- A false bond made to be sold: čl. 256 and čl. 373 st. 1. -/
def bond : Case := { witness with document := .otherSecurity }

/-- If a bill is a security, the bands do collide: seven years are allowed by čl. 256 st. 1 and above the ceiling of čl. 373 st. 2. -/
theorem collide : Collide (securityMay true) documentMust witness :=
  ⟨Norm.applies_of_no_exceptions rfl ⟨Or.inr ⟨rfl, Or.inl rfl⟩, by decide, rfl⟩,
    Norm.applies_of_no_exceptions rfl (Or.inr (by decide)),
    .prison 84, ⟨by decide, by decide⟩, fun h => absurd (show 3 ≤ 84 ∧ 84 ≤ 60 from h).2 (by decide)⟩

/-- Every forged security of čl. 256 st. 1 is a forged document of čl. 373 st. 1, and not the other way round, whether or not bills and cheques are securities. -/
theorem narrower (wide : Bool) : (∀ s, ForgesSecurity wide s → ForgesDocument s) ∧
    ∃ s, ForgesDocument s ∧ ¬ ForgesSecurity wide s :=
  ⟨fun _ h => Or.inr fun h' => Aim.noConfusion (h.2.2.symm.trans h'),
    asProof, Or.inr (by decide), fun h => Aim.noConfusion h.2.2⟩

/-- Čl. 256 is the special rule and prevails over the whole of čl. 373 (seven years, above the ceiling of čl. 373 st. 2). -/
theorem settled (wide : Bool) : Settled (securityMay wide) documentMust :=
  settled_specialis_within_act rfl rfl rfl (narrower wide) (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- The same for a punishment čl. 373 allows and čl. 256 forbids (six months, a fine). -/
theorem settled_floor (wide : Bool) : Settled (securityMust wide) documentMay :=
  settled_specialis_within_act rfl rfl rfl (narrower wide) (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- So the bands are no genuine conflict in any situation, in either direction, whether or not bills and cheques are securities. -/
theorem no_conflict (wide : Bool) :
    ¬ GenuineConflict (securityMay wide) documentMust ∧ ¬ GenuineConflict (securityMust wide) documentMay :=
  ⟨fun ⟨_, h⟩ => not_genuine_of_settled (Or.inl (settled wide)) h,
    fun ⟨_, h⟩ => not_genuine_of_settled (Or.inl (settled_floor wide)) h⟩

/-! ## The readings not taken -/

/-- Čl. 373 st. 2 as a rule of its own, apart from the offence it grades. -/
def named2Alone : Norm Case Punishment :=
  { source := kzSource "čl. 373 st. 2"
    scope := fun s => ForgesDocument s ∧ Named s.document
    deontic := .duty fun _ p => band373Named p }

/-- Then, if bills are securities, the conditions would cross (a false bond to be sold; a false bill as proof) and nothing would order the bands. -/
theorem conflict_if_st2_alone : GenuineConflict (securityMay true) named2Alone :=
  ⟨witness,
    ⟨collide.1, Norm.applies_of_no_exceptions rfl ⟨Or.inr (by decide), Or.inl rfl⟩,
      .prison 84, ⟨by decide, by decide⟩, fun h => absurd (show 3 ≤ 84 ∧ 84 ≤ 60 from h).2 (by decide)⟩,
    unsettled_within_act_of_incomparable rfl
      (not_moreSpecific_of (t := bond) ⟨Or.inl rfl, by decide, rfl⟩ (fun h => absurd h.2 (by decide)))
      (not_moreSpecific_of (t := asProof) ⟨Or.inr (by decide), Or.inl rfl⟩ (fun h => Aim.noConfusion h.2.2))
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-- If bills and cheques are not securities, čl. 256 and čl. 373 st. 2 have no case in common. -/
theorem no_collision_if_not_securities (s : Case) : ¬ Collide (securityMay false) named2Alone s := by
  intro ⟨h1, h2, _⟩
  rcases h1.1.1 with h | ⟨h, _⟩
  · have hn : Named s.document := h2.1.2
    rw [h] at hn
    exact absurd hn (by decide)
  · exact Bool.noConfusion h

/-- Čl. 256 st. 1 if čl. 373 st. 2, by naming the bill and the cheque, takes them out of it. -/
def securityWithoutNamed : Norm Case Punishment :=
  { securityMay true with
    exceptions := [{ source := kzSource "čl. 373 st. 2", holds := fun s => s.document = .bill ∨ s.document = .cheque }] }

/-- Then nothing collides either: only čl. 373 st. 2 applies to a bill or a cheque. -/
theorem no_collision_if_st2_takes_them (s : Case) : ¬ Collide securityWithoutNamed named2Alone s := by
  intro ⟨h1, h2, _⟩
  have hx := h1.2 _ (List.mem_singleton.mpr rfl)
  rcases h1.1.1 with h | ⟨_, h⟩
  · have hn : Named s.document := h2.1.2
    rw [h] at hn
    exact absurd hn (by decide)
  · exact hx h

/-! ## Were they two offences

Čl. 54 st. 1: 'Ako je počinitelj jednom radnjom ili s više radnji počinio više krivičnih djela za koja mu se istovremeno sudi, sud će najprije
utvrditi kazne za svako od tih krivičnih djela …'. -/

/-- A sentence determined for one of two offences: `first` tells whether it is the one for čl. 256. -/
structure Fixing where
  first : Bool
  punishment : Punishment

/-- Čl. 256, bounding only the sentence for its own offence. -/
def securityIfTwo : Norm Case Fixing :=
  { source := kzSource "čl. 256 st. 1", scope := ForgesSecurity true
    deontic := .permission fun _ f => f.first = true ∧ band256 f.punishment }

/-- Čl. 373, bounding only the sentence for its own offence. -/
def documentIfTwo : Norm Case Fixing :=
  { source := kzSource "čl. 373 st. 1, 2", scope := ForgesDocument
    deontic := .duty fun s f => f.first = false → band373 s.document f.punishment }

/-- On that reading nothing collides. -/
theorem no_collision_if_two (s : Case) : ¬ Collide securityIfTwo documentIfTwo s := by
  intro ⟨_, _, _, ⟨h, _⟩, hn⟩
  exact hn fun h' => Bool.noConfusion (h.symm.trans h')

end BihLaw.Findings.Bih2250
