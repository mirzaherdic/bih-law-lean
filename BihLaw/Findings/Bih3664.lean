import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-3664: a responsible person who enters untrue data in business books they must keep: a fine or up to three years (čl. 255 st. 1) vs six months to five years (čl. 383 st. 1)

Krivični zakon Brčko distrikta Bosne i Hercegovine (Službeni glasnik Brčko distrikta BiH 19/20 (prečišćeni tekst), 3/24, 14/24; the consolidated text with 3/24 and 14/24 applied in corpus/). Formalized in MH-2646.

The law: 'Ko u poslovne ili trgovačke knjige, isprave ili spise koje je dužan voditi na osnovu zakona ili drugog propisa, unese neistinite podatke ili ne unese neki važan podatak, ili
svojim potpisom ili pečatom ovjeri …, kaznit će se novčanom kaznom ili kaznom zatvora do tri godine.' (čl. 255 st. 1). 'Službeno ili odgovorno lice u Brčko distriktu koje u službenu ili
poslovnu ispravu, knjigu ili spis, unese neistinite podatke ili ne unese kakav važan podatak, ili svojim potpisom ili službenim pečatom ovjeri …, kaznit će se kaznom zatvora od šest
mjeseci do pet godina.' (čl. 383 st. 1).

Modelling choices.
* Who must keep the books. For a company the Zakon o preduzećima (49/11, 11/20) čl. 36 st. 1 puts the duty on the company ('Svako preduzeće je dužno da vodi svoje poslovne knjige'), and
  its čl. 33 st. 1 makes the management answer only for the accounts. The Zakon o računovodstvu it refers to is not in corpus/. A person bound themselves is the bankruptcy trustee:
  'Stečajni upravnik je dužan da: a) vodi poslovne knjige ili odredi lice koje će to činiti' (Zakon o stečaju, 18/25 consolidated, čl. 78 st. 3). So the witness is a trustee who keeps
  the books. The trustee manages the property of the debtor company (čl. 78 st. 1) and so is its responsible person (čl. 2 st. 5); were the trustee an official, čl. 383 would reach them too.
* `conflict` needs a duty of the person. If the company's duty is enough for whoever keeps its books, a director collides too: `conflict_director`. If not, the director's entry falls under
  čl. 383 only: `no_collision_director_if_own_duty_needed`.
* Business books are within čl. 383 st. 1, which names 'poslovnu ispravu, knjigu ili spis' beside the official ones.
* Specialty. The conditions cross: čl. 383 asks for an official or responsible person and covers papers nobody must keep; čl. 255 covers 'ko', also a trader working for themselves (Zakon o
  porezu na dohodak čl. 20, 43). They cross also where only the entry in business papers is compared (`conflict_entry`). For the signature alone čl. 383 would be the special rule
  (`settled_signature_if_divided`), so the witness is an entry. If whoever must keep the books were by that alone a responsible person, čl. 255 would prevail for entries
  (`settled_entry_if_keeper_responsible`); čl. 2 st. 5 asks for tasks entrusted in a company or other legal person, which a sole trader does not have.
* One offence: the same person, entry, book and harm (untrue business records); čl. 383 adds the position of the offender.
* Mitigation (čl. 51 st. 1 tač. e) brings six months down to 30 days of prison, never to a fine: the witness punishment is a fine (`collide_mitigated`).
* Conduct: the punishment determined for the act. A statutory band is a permission for the court to choose within it and a duty to stay within it (čl. 49 st. 1: 'Sud će
  učiniocu krivičnog djela odmjeriti kaznu u granicama koje su zakonom propisane za to krivično djelo'), as in BIH-0096. As two duties only, overlapping bands would not collide.
  Prison has the general minimum of 30 days and maximum of 20 years (čl. 43 st. 1), written as 1 and 240 months; terms counted in days are not modelled.
* One offence described twice, or two (čl. 54 st. 1)? The test is in `docs/method/conflicts--fines-and-penalties.md`, "Two penalty bands for one act". Were they two, each band
  would bound its own sentence: `no_collision_if_two`.
* Priority: one act, so posterior does not order the two; neither article names the other.
-/

namespace BihLaw.Findings.Bih3664

/-- Conduct: the punishment determined for the act. -/
inductive Punishment where
  | fine
  | prison (months : Nat)
  deriving DecidableEq, Repr

/-- 'Kaznom zatvora od … do …': prison from `lo` to `hi` months, no fine. -/
def prisonFromTo (lo hi : Nat) : Punishment → Prop
  | .fine => False
  | .prison m => lo ≤ m ∧ m ≤ hi

/-- 'Novčanom kaznom ili kaznom zatvora do …': a fine, or prison from the general minimum to `hi` months. -/
def fineOrPrisonTo (hi : Nat) : Punishment → Prop
  | .fine => True
  | .prison m => 1 ≤ m ∧ m ≤ hi

def kzSource (article : String) : Source :=
  { jurisdiction := .brcko, rank := .law, act := "Krivični zakon Brčko distrikta Bosne i Hercegovine",
    gazette := "Službeni glasnik Brčko distrikta BiH 19/20 (prečišćeni tekst), 3/24, 14/24", article }

/-- What the offender does with the paper. -/
inductive Act where
  /-- Enters untrue data, or leaves out an important one. -/
  | entry
  /-- Certifies the untrue paper by signature or seal, or so enables its making. -/
  | signature
  deriving DecidableEq, Repr

/-- Someone makes a paper untrue, with intent. -/
structure Case where
  act : Act
  /-- A business or trade book, document or file; otherwise an official one. -/
  business : Bool
  /-- A law or another regulation binds the offender in person to keep it (čl. 255 st. 1). -/
  boundSelf : Bool
  /-- It binds the company, for which the offender keeps the paper. -/
  keepsForBoundCompany : Bool
  /-- An official or responsible person (čl. 2 st. 3, 5; čl. 383 st. 1). -/
  officialOrResponsible : Bool
  /-- The court finds particularly mitigating circumstances (čl. 50). -/
  mitigated : Bool
  deriving DecidableEq, Repr

/-- Čl. 255 st. 1, quoted above: a business paper; for an entry, the offender's own duty to keep it. The court may impose a fine or up to three years. -/
def books255 : Norm Case Punishment :=
  { source := kzSource "čl. 255 st. 1"
    scope := fun s => s.business = true ∧ (s.act = .entry → s.boundSelf = true)
    deontic := .permission fun _ p => fineOrPrisonTo 36 p }

/-- Čl. 383 st. 1, quoted above: an official or responsible person; the paper may be official or business (every `Case`). The court must stay within six months to five years; with
mitigation the floor is 30 days. -/
def forgery383 : Norm Case Punishment :=
  { source := kzSource "čl. 383 st. 1"
    scope := fun s => s.officialOrResponsible = true
    deontic := .duty fun s p => prisonFromTo (if s.mitigated then 1 else 6) 60 p }

/-- Witness: the bankruptcy trustee of a company, who keeps its books, enters sales that never took place. -/
def witness : Case :=
  { act := .entry, business := true, boundSelf := true, keepsForBoundCompany := true, officialOrResponsible := true, mitigated := false }

/-- A trader working for themselves does the same in the books they must keep: čl. 255 only. -/
def trader : Case := { witness with officialOrResponsible := false, keepsForBoundCompany := false }

/-- An untrue entry in a business record no regulation asks for: čl. 383 only. -/
def voluntaryRecord : Case := { witness with boundSelf := false, keepsForBoundCompany := false }

/-- The witness in words: the bankruptcy trustee of a company keeps its books and enters invented sales. The bankruptcy law binds the trustee to keep them, so čl. 255 st. 1 applies;
the trustee manages the company's property and the ledger is a business book, so čl. 383 st. 1 applies. A fine is allowed by the first and forbidden by the second. -/
theorem conflict : GenuineConflict books255 forgery383 :=
  ⟨witness,
    ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, fun _ => rfl⟩, Norm.applies_of_no_exceptions rfl rfl, .fine, trivial, fun h => h⟩,
    unsettled_within_act_of_incomparable rfl
      (not_moreSpecific_of (t := trader) ⟨rfl, fun _ => rfl⟩ (fun h => Bool.noConfusion h))
      (not_moreSpecific_of (t := voluntaryRecord) rfl (fun h => Bool.noConfusion (h.2 rfl)))
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-- Mitigating circumstances never turn the prison of čl. 383 st. 1 into a fine. -/
theorem collide_mitigated : Collide books255 forgery383 { witness with mitigated := true } :=
  ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, fun _ => rfl⟩, Norm.applies_of_no_exceptions rfl rfl, .fine, trivial, fun h => h⟩

/-! ## The director of a company, whose books the law binds the company to keep -/

/-- Čl. 255 st. 1 if the duty of the company counts for the person who keeps its books. -/
def books255Company : Norm Case Punishment :=
  { books255 with scope := fun s => s.business = true ∧ (s.act = .entry → s.boundSelf = true ∨ s.keepsForBoundCompany = true) }

/-- A director keeps the company's books and is not bound in person. -/
def director : Case := { witness with boundSelf := false }

/-- On that reading a director who enters invented sales is in the same position. -/
theorem conflict_director : GenuineConflictAt books255Company forgery383 director :=
  ⟨⟨Norm.applies_of_no_exceptions rfl ⟨rfl, fun _ => .inr rfl⟩, Norm.applies_of_no_exceptions rfl rfl, .fine, trivial, fun h => h⟩,
    unsettled_within_act_of_incomparable rfl
      (not_moreSpecific_of (t := trader) ⟨rfl, fun _ => .inl rfl⟩ (fun h => Bool.noConfusion h))
      (not_moreSpecific_of (t := voluntaryRecord) rfl (fun h => (h.2 rfl).elim (fun h => Bool.noConfusion h) (fun h => Bool.noConfusion h)))
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-- If the offender's own duty is needed, the director's entry is under čl. 383 only. -/
theorem no_collision_director_if_own_duty_needed : ¬ Collide books255 forgery383 director :=
  fun h => Bool.noConfusion (h.1.1.2 rfl)

/-! ## The alternatives compared one by one -/

/-- Čl. 255 st. 1, only the entry in a business paper. -/
def entry255 : Norm Case Punishment :=
  { books255 with scope := fun s => s.act = .entry ∧ s.business = true ∧ s.boundSelf = true }

/-- Čl. 383 st. 1, only the entry in a business paper. -/
def entry383 : Norm Case Punishment :=
  { forgery383 with scope := fun s => s.act = .entry ∧ s.business = true ∧ s.officialOrResponsible = true }

/-- The conflict stands where only the entry in business papers is compared. -/
theorem conflict_entry : GenuineConflict entry255 entry383 :=
  ⟨witness,
    ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl⟩, Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl⟩, .fine, trivial, fun h => h⟩,
    unsettled_within_act_of_incomparable rfl
      (not_moreSpecific_of (t := trader) ⟨rfl, rfl, rfl⟩ (fun h => Bool.noConfusion h.2.2))
      (not_moreSpecific_of (t := voluntaryRecord) ⟨rfl, rfl, rfl⟩ (fun h => Bool.noConfusion h.2.2))
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-- Čl. 255 st. 1, only the signature on a business paper. -/
def signature255 : Norm Case Punishment :=
  { books255 with scope := fun s => s.act = .signature ∧ s.business = true }

/-- Čl. 383 st. 1, only the signature on a business paper. -/
def signature383 : Norm Case Punishment :=
  { forgery383 with scope := fun s => s.act = .signature ∧ s.business = true ∧ s.officialOrResponsible = true }

/-- For the signature alone, business papers compared apart from official ones, čl. 383 st. 1 is the special rule. -/
theorem settled_signature_if_divided : Settled signature383 signature255 :=
  settled_specialis_within_act rfl rfl rfl
    ⟨fun _ h => ⟨h.1, h.2.1⟩, { trader with act := .signature }, ⟨rfl, rfl⟩, fun h => Bool.noConfusion h.2.2⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- Čl. 383 st. 1 for entries, if whoever must keep the books were a responsible person. -/
def entry383Wide : Norm Case Punishment :=
  { forgery383 with scope := fun s => s.act = .entry ∧ s.business = true ∧ (s.officialOrResponsible = true ∨ s.boundSelf = true) }

/-- Not taken: on that reading čl. 255 st. 1 is the special rule for entries and prevails. -/
theorem settled_entry_if_keeper_responsible : Settled entry255 entry383Wide :=
  settled_specialis_within_act rfl rfl rfl
    ⟨fun _ h => ⟨h.1, h.2.1, Or.inr h.2.2⟩, voluntaryRecord, ⟨rfl, rfl, Or.inl rfl⟩, fun h => Bool.noConfusion h.2.2⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-! ## Were they two offences

Čl. 54 st. 1: 'Ako je izvršilac jednom radnjom ili s više radnji izvršio više krivičnih djela za koja mu se istovremeno sudi, sud će prvo utvrditi kazne za svako od tih
krivičnih djela …'. -/

/-- A sentence determined for one of two offences: `first` tells whether it is the one for `books255`. -/
structure Fixing where
  first : Bool
  punishment : Punishment

/-- `books255`, bounding only the sentence for its own offence. -/
def firstIfTwo : Norm Case Fixing :=
  { source := books255.source
    scope := books255.scope
    exceptions := books255.exceptions
    deontic := .permission fun _ f => f.first = true ∧ fineOrPrisonTo 36 f.punishment }

/-- `forgery383`, bounding only the sentence for its own offence. -/
def secondIfTwo : Norm Case Fixing :=
  { source := forgery383.source
    scope := forgery383.scope
    exceptions := forgery383.exceptions
    deontic := .duty fun _ f => f.first = false → prisonFromTo 6 60 f.punishment }

/-- On the reading not taken nothing collides. -/
theorem no_collision_if_two (s : Case) : ¬ Collide firstIfTwo secondIfTwo s := by
  intro ⟨_, _, _, ⟨h, _⟩, hn⟩
  exact hn fun h' => Bool.noConfusion (h.symm.trans h')

end BihLaw.Findings.Bih3664
