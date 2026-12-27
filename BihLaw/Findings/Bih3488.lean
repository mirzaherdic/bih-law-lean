import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-3488: a responsible person who enters untrue data in business books: up to five years (čl. 349 st. 1) vs six months to five years (čl. 262 st. 2)

Krivični zakonik Republike Srpske (Službeni glasnik Republike Srpske 64/17 to 78/26, all gazettes in `kzSource`; no official consolidated text, the text is composed in
corpus/rs/krivicni-zakonik-republike-srpske). Formalized in MH-2469.

The law: 'Kaznom iz stava 1. ovog člana [zatvora od šest mjeseci do pet godina] kazniće se i ko u poslovne ili trgovačke knjige, isprave ili spise koje je dužan da vodi na osnovu zakona ili drugog
propisa, unese neistinite podatke ili ne unese neki važan podatak, ili svojim potpisom ili pečatom ovjeri poslovnu ili trgovačku knjigu, ispravu ili spis sa neistinitom sadržinom, ili … omogući
pravljenje …' (čl. 262 st. 2). 'Službeno ili odgovorno lice koje u službenu ili poslovnu ispravu, knjigu ili spis unese neistinite podatke ili ne unese neki važan podatak, ili svojim potpisom,
odnosno službenim pečatom ovjeri …, ili koje … omogući pravljenje …, kazniće se kaznom zatvora do pet godina.' (čl. 349 st. 1).

Modelling choices.
* Business books are within čl. 349 st. 1, though its heading speaks of the 'službena isprava': the text names 'poslovnu ispravu, knjigu ili spis' beside the official ones.
* Who must keep the books. The RS law on accounting is not in corpus/. The Zakon o porezu na dobit (Službeni glasnik Republike Srpske 94/15 to 114/25) čl. 56 st. 1 binds the taxpayer, so the
  company, to 'vođenje poslovnih knjiga'; that the person in the company who keeps them is bound too ('dužan da vodi') is an inference. The witness is a director who keeps the books. Were only the
  company bound, an entry by its director would fall under čl. 349 alone: `no_collision_if_only_company_bound`.
* The conditions cross. Čl. 349 asks for an official or responsible person (čl. 123 st. 1 tač. 3, 6) and covers every business or official paper; čl. 262 st. 2 covers 'ko', also a trader with books of
  their own (Zakon o porezu na dohodak, Službeni glasnik Republike Srpske 60/15 to 114/25, čl. 27 st. 1), and asks for a duty to keep them. So also where only the entry in business papers is compared:
  `conflict_entry`. For a signature, where čl. 262 names no duty, that division would make čl. 349 special (`settled_signature_if_divided`): the witness is an entry.
* Were every keeper of books a responsible person, čl. 262 would be special for entries: `settled_entry_if_keeper_responsible`. Not taken: čl. 123 st. 1 tač. 6 asks for tasks in a legal person.
* Only the minimum differs. The witness has no mitigating circumstances and no plea agreement (čl. 53); with them a fine may take the place of prison under both articles (čl. 54 st. 1 tač. 7), and
  nothing is claimed. A court can avoid the clash by a sentence of six months or more.
* One offence: the same person, the same entry, the same harm, untrue business records, in nearly the same words. The chapters differ (economy; legal transactions), which decides nothing alone.
* Conduct: the term of prison the court determines for the act, in months. A fine beside it is left out: it does not change whether the term is within a band. A statutory band bounds the
  court and leaves the choice within it to the court (čl. 52 st. 1: 'Sud će učiniocu krivičnog djela odmjeriti kaznu u granicama koje su zakonom propisane za to krivično djelo'): as in
  BIH-0096, one band is the permission to choose within it, the other the duty to stay within it. As two duties only, overlapping bands would not collide.
* Were the act two offences, čl. 56 st. 1 would have a sentence determined for each and nothing would collide: `no_collision_if_two`. The test is in
  `docs/method/conflicts--fines-and-penalties.md`, "Two penalty bands for one act".
* Priority: one act, so posterior does not order the two; neither article names the other or gives way to a graver offence (as čl. 249 st. 1 does).
-/

namespace BihLaw.Findings.Bih3488

/-- 'Kaznom zatvora od … do …', in months; 'do …' starts at the general minimum of three months (čl. 46 st. 1). -/
def prisonFromTo (lo hi : Nat) (months : Nat) : Prop := lo ≤ months ∧ months ≤ hi

def kzSource (article : String) : Source :=
  { jurisdiction := .rs, rank := .law, act := "Krivični zakonik Republike Srpske",
    gazette := "Službeni glasnik Republike Srpske 64/17, 104/18 (Odluka Ustavnog suda), 15/21, 89/21, 73/23, 105/24 (Odluka Ustavnog suda), 19/25, 31/25, 85/25 (Odluka Ustavnog suda), 92/25, 25/26, 78/26; Službeni glasnik BiH 9/24, 36/25 (Odluke Ustavnog suda BiH); www.ohr.int – Odluka visokog predstavnika 12/23", article }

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
  /-- The offender is bound by a law or another regulation to keep it (čl. 262 st. 2). -/
  boundToKeep : Bool
  /-- An official or responsible person (čl. 123 st. 1 tač. 3, 6; čl. 349 st. 1). -/
  officialOrResponsible : Bool
  /-- There is a ground for a sentence below the minimum (čl. 53). -/
  mitigated : Bool
  deriving DecidableEq, Repr

/-- Čl. 349 st. 1, quoted above. Condition encoded: an official or responsible person; the paper may be official or business (every `Case`). The court may impose any term up to five years. -/
def forgery349 : Norm Case Nat :=
  { source := kzSource "čl. 349 st. 1"
    scope := fun s => s.officialOrResponsible = true
    exceptions := []
    deontic := .permission fun _ m => prisonFromTo 3 60 m }

/-- Čl. 262 st. 2, quoted above. Conditions encoded: a business paper; for an entry, the duty to keep it. The court must stay within six months to five years; the minimum is not claimed where
the sentence may be mitigated. -/
def books262 : Norm Case Nat :=
  { source := kzSource "čl. 262 st. 2"
    scope := fun s => s.business = true ∧ (s.act = .entry → s.boundToKeep = true)
    exceptions := []
    deontic := .duty fun s m => prisonFromTo (if s.mitigated then 3 else 6) 60 m }

/-- Witness: the director of a small company, who keeps its books, enters sales that never took place in the general ledger. -/
def witness : Case := { act := .entry, business := true, boundToKeep := true, officialOrResponsible := true, mitigated := false }

/-- A trader working for themselves does the same in the books they must keep: čl. 262 only. -/
def trader : Case := { witness with officialOrResponsible := false }

/-- A director enters untrue data in a business record no regulation asks for: čl. 349 only. -/
def voluntaryRecord : Case := { witness with boundToKeep := false }

/-- The witness in words: the director of a small company, who keeps its books, enters invented sales in the general ledger, without mitigating circumstances. They are the responsible person and the
ledger is a business book (čl. 349 st. 1); they are bound to keep it (čl. 262 st. 2). Four months of prison are within the first band and below the second, which begins at six months. Each article
has cases the other lacks. -/
theorem conflict : GenuineConflict forgery349 books262 :=
  ⟨witness,
    ⟨Norm.applies_of_no_exceptions rfl rfl, Norm.applies_of_no_exceptions rfl ⟨rfl, fun _ => rfl⟩, 4, ⟨by decide, by decide⟩, fun h => absurd h.1 (by decide)⟩,
    unsettled_within_act_of_incomparable rfl
      (not_moreSpecific_of (t := voluntaryRecord) rfl (fun h => Bool.noConfusion (h.2 rfl)))
      (not_moreSpecific_of (t := trader) ⟨rfl, fun _ => rfl⟩ (fun h => Bool.noConfusion h))
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-! ## The alternatives compared one by one -/

/-- Čl. 349 st. 1, only the entry in a business paper. -/
def entry349 : Norm Case Nat :=
  { forgery349 with scope := fun s => s.act = .entry ∧ s.business = true ∧ s.officialOrResponsible = true }

/-- Čl. 262 st. 2, only the entry. -/
def entry262 : Norm Case Nat :=
  { books262 with scope := fun s => s.act = .entry ∧ s.business = true ∧ s.boundToKeep = true }

/-- The conflict stands where only the entry in business papers is compared. -/
theorem conflict_entry : GenuineConflict entry349 entry262 :=
  ⟨witness,
    ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl⟩, Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl⟩, 4, ⟨by decide, by decide⟩, fun h => absurd h.1 (by decide)⟩,
    unsettled_within_act_of_incomparable rfl
      (not_moreSpecific_of (t := voluntaryRecord) ⟨rfl, rfl, rfl⟩ (fun h => Bool.noConfusion h.2.2))
      (not_moreSpecific_of (t := trader) ⟨rfl, rfl, rfl⟩ (fun h => Bool.noConfusion h.2.2))
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-- Čl. 349 st. 1, only the signature on a business paper. -/
def signature349 : Norm Case Nat :=
  { forgery349 with scope := fun s => s.act = .signature ∧ s.business = true ∧ s.officialOrResponsible = true }

/-- Čl. 262 st. 2, only the signature. -/
def signature262 : Norm Case Nat := { books262 with scope := fun s => s.act = .signature ∧ s.business = true }

/-- For the signature alone, business papers compared apart from official ones, čl. 349 st. 1 is the special rule. -/
theorem settled_signature_if_divided : Settled signature349 signature262 :=
  settled_specialis_within_act rfl rfl rfl
    ⟨fun _ h => ⟨h.1, h.2.1⟩, { trader with act := .signature }, ⟨rfl, rfl⟩, fun h => Bool.noConfusion h.2.2⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- Čl. 349 st. 1 for entries, if whoever must keep the books were a responsible person. -/
def entry349Wide : Norm Case Nat :=
  { forgery349 with scope := fun s => s.act = .entry ∧ s.business = true ∧ (s.officialOrResponsible = true ∨ s.boundToKeep = true) }

/-- Not taken: on that reading čl. 262 st. 2 is the special rule for entries and prevails. -/
theorem settled_entry_if_keeper_responsible : Settled entry262 entry349Wide :=
  settled_specialis_within_act rfl rfl rfl
    ⟨fun _ h => ⟨h.1, h.2.1, Or.inr h.2.2⟩, voluntaryRecord, ⟨rfl, rfl, Or.inl rfl⟩, fun h => Bool.noConfusion h.2.2⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- Not taken: if only the company were bound to keep the books, an entry by its director would not fall under čl. 262 st. 2. -/
theorem no_collision_if_only_company_bound (s : Case) (he : s.act = .entry) (hb : s.boundToKeep = false) : ¬ Collide forgery349 books262 s := by
  intro ⟨_, h, _⟩
  exact Bool.noConfusion (hb.symm.trans (h.1.2 he))

/-! ## Were they two offences

Čl. 56 st. 1: 'Ako je učinilac jednom radnjom ili sa više radnji učinio više krivičnih djela za koja mu se istovremeno sudi, sud će prethodno utvrditi kazne za svako od tih
djela …'. -/

/-- A sentence determined for one of two offences: `first` tells whether it is the one for the offence of `forgery349`. -/
structure Fixing where
  first : Bool
  months : Nat

/-- The band of `forgery349`, bounding only the sentence for its own offence. -/
def firstIfTwo : Norm Case Fixing :=
  { source := forgery349.source, scope := forgery349.scope, exceptions := forgery349.exceptions
    deontic := .permission fun _ f => f.first = true ∧ prisonFromTo 3 60 f.months }

/-- The band of `books262`, bounding only the sentence for its own offence. -/
def secondIfTwo : Norm Case Fixing :=
  { source := books262.source, scope := books262.scope, exceptions := books262.exceptions
    deontic := .duty fun s f => f.first = false → prisonFromTo (if s.mitigated then 3 else 6) 60 f.months }

/-- On the reading not taken nothing collides. -/
theorem no_collision_if_two (s : Case) : ¬ Collide firstIfTwo secondIfTwo s := by
  intro ⟨_, _, _, ⟨h, _⟩, hn⟩
  exact hn fun h' => Bool.noConfusion (h.symm.trans h')

end BihLaw.Findings.Bih3488
