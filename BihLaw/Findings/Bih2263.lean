import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-2263: a responsible person who enters untrue data in business books: a fine or up to three years (čl. 261 st. 1) vs six months to five years (čl. 389 st. 1)

Krivični zakon Federacije Bosne i Hercegovine (Službene novine Federacije BiH 36/03, 37/03 (ispr.), 21/04 (ispr.), 69/04, 18/05, 42/10, 42/11, 59/14, 76/14, 46/16, 75/17, 31/23, 58/25;
36/03 with every amending act applied in corpus/, no official consolidated text). Formalized in MH-1623.

The law: 'Ko u poslovne ili trgovačke knjige, isprave ili spise koje je dužan voditi na osnovu zakona ili drugog propisa unese neistinite podatke ili ne unese neki važan podatak,
ili svojim potpisom ili pečatom ovjeri poslovnu ili trgovačku knjigu, ispravu ili spis s neistinitim sadržajem, ili svojim potpisom ili pečatom omogući izradu …, kaznit će se
novčanom kaznom ili kaznom zatvora do tri godine.' (čl. 261 st. 1). 'Službena ili odgovorna osoba u Federaciji koja u službenu ili poslovnu ispravu, knjigu ili spis unese
neistinite podatke ili ne unese kakav važan podatak, ili svojim potpisom ili službenim pečatom ovjeri …, ili koja … omogući izradu …, kaznit će se kaznom zatvora od šest mjeseci do
pet godina.' (čl. 389 st. 1).

Modelling choices.
* Business books are always within čl. 389 st. 1, which names 'poslovnu ispravu, knjigu ili spis' beside the official ones. It is not confined to papers of an authority.
* Who must keep the books. In a company the law on accounting (Zakon o računovodstvu i reviziji u Federaciji Bosne i Hercegovine, Službene novine Federacije BiH 15/21) puts the
  duty on the legal person (čl. 8 st. 1) and on persons in it: 'Odgovornost za računovodstvene i knjigovodstvene poslove nosi lice ovlašteno za zastupanje pravnog lica u svojstvu
  direktora pravnog lica' (čl. 8 st. 3), and 'Lica koja vode poslovne knjige … dužna su knjigovodstvene isprave proknjižiti u poslovnim knjigama' (čl. 15 st. 3). A director
  who keeps the books is bound by both, and is a responsible person (čl. 2 st. 6): the witness.
* Specialty. The conditions cross. Čl. 389 st. 1 asks for an official or responsible person and covers every business or official document; čl. 261 st. 1 covers 'ko', also a trader
  who keeps books of their own ('Poduzetnik je fizičko lice … koje svoje poslovne knjige vodi u skladu sa propisima o porezu na dohodak', law on accounting čl. 2 tač. h), and asks
  for a duty to keep them. They cross also where only the entry in business papers is compared (`conflict_entry`), so the finding does not depend on dividing the lists. For
  certifying by signature, where čl. 261 names no duty, that division would make čl. 389 the special rule (`settled_signature_if_divided`): the witness is an entry.
* If whoever must keep business books were by that alone a responsible person, čl. 261 would be the narrower rule for entries and prevail: `settled_entry_if_keeper_responsible`.
  Not taken: čl. 261 says 'ko', and čl. 2 st. 6 asks for tasks entrusted in a company or other legal person, which nobody entrusts to a trader working for themselves.
* One offence: the same person, the same entry in the same book, the same harm, untrue business records; the two texts describe it in nearly the same words. Čl. 389 adds the
  position of the offender. The chapters differ (economy; office), which decides nothing alone.
* Mitigation (čl. 50, 51 st. 1 tač. e) brings the floor of six months down to 30 days of prison, never to a fine: the witness punishment is a fine.
* Conduct: the punishment determined for the act. A statutory band bounds the court and leaves the choice within it to the court (čl. 49 st. 1: 'Sud će
  učinitelju krivičnog djela odmjeriti kaznu u granicama koje su zakonom propisane za to krivično djelo'): as in BIH-0096, one band is the permission
  to choose within it, the other the duty to stay within it. As two duties only, overlapping bands would not collide.
  Prison has the general minimum of 30 days (čl. 43 st. 1), written as one month; terms counted in days are not modelled.
* One offence described twice, or two (čl. 54 st. 1)? The test is in `docs/method/conflicts.md`, "Two penalty bands for one act". Were they two, each band
  would bound its own sentence: `no_collision_if_two`.
* Priority: one act, so posterior does not order the two; neither article names the other or gives way to a graver offence (as čl. 216 st. 2, 227, 270 and
  315 do).
-/

namespace BihLaw.Findings.Bih2263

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
  { jurisdiction := .fbih, rank := .law, act := "Krivični zakon Federacije Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 36/03, 37/03 (ispr.), 21/04 (ispr.), 69/04, 18/05, 42/10, 42/11, 59/14, 76/14, 46/16, 75/17, 31/23, 58/25", article }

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
  /-- The offender is bound by a law or another regulation to keep it (čl. 261 st. 1). -/
  boundToKeep : Bool
  /-- An official or responsible person (čl. 2 st. 3, 6; čl. 389 st. 1). -/
  officialOrResponsible : Bool
  /-- The court finds particularly mitigating circumstances (čl. 50). -/
  mitigated : Bool
  deriving DecidableEq, Repr

/-- Čl. 261 st. 1, quoted above. Conditions encoded: a business paper; for an entry, the duty to keep it. The court may impose a fine or up to three years. -/
def books261 : Norm Case Punishment :=
  { source := kzSource "čl. 261 st. 1"
    scope := fun s => s.business = true ∧ (s.act = .entry → s.boundToKeep = true)
    deontic := .permission fun _ p => fineOrPrisonTo 36 p }

/-- Čl. 389 st. 1, quoted above. Conditions encoded: an official or responsible person; the paper may be official or business (every `Case`). The court must stay within six
months to five years; with mitigation the floor is 30 days. -/
def forgery389 : Norm Case Punishment :=
  { source := kzSource "čl. 389 st. 1"
    scope := fun s => s.officialOrResponsible = true
    deontic := .duty fun s p => prisonFromTo (if s.mitigated then 1 else 6) 60 p }

/-- Witness: the director of a small company, who keeps its books, enters sales that never took place in the general ledger. -/
def witness : Case :=
  { act := .entry, business := true, boundToKeep := true, officialOrResponsible := true, mitigated := false }

/-- A trader working for themselves does the same in the books they must keep: čl. 261 only. -/
def trader : Case := { witness with officialOrResponsible := false }

/-- A director enters untrue data in a business record no regulation asks for: čl. 389 only. -/
def voluntaryRecord : Case := { witness with boundToKeep := false }

theorem collide : Collide books261 forgery389 witness :=
  ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, fun _ => rfl⟩, Norm.applies_of_no_exceptions rfl rfl, .fine, trivial, fun h => h⟩

/-- The witness in words: the director of a small company, who keeps its books, enters invented sales in the general ledger. The law binds them to keep it, so čl. 261 st. 1 applies;
they are the responsible person of the company and the ledger is a business book, so čl. 389 st. 1 applies. A fine is allowed by the first and forbidden by the second. Neither
article names the other, and each has cases the other lacks. -/
theorem conflict : GenuineConflict books261 forgery389 :=
  ⟨witness, collide,
    unsettled_within_act_of_incomparable rfl
      (not_moreSpecific_of (t := trader) ⟨rfl, fun _ => rfl⟩ (fun h => Bool.noConfusion h))
      (not_moreSpecific_of (t := voluntaryRecord) rfl (fun h => Bool.noConfusion (h.2 rfl)))
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-- Mitigating circumstances do not remove the collision: they never turn the prison of čl. 389 st. 1 into a fine. -/
theorem collide_mitigated : Collide books261 forgery389 { witness with mitigated := true } :=
  ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, fun _ => rfl⟩, Norm.applies_of_no_exceptions rfl rfl, .fine, trivial, fun h => h⟩

/-! ## The alternatives compared one by one -/

/-- Čl. 261 st. 1, only the entry in a business paper. -/
def entry261 : Norm Case Punishment :=
  { books261 with scope := fun s => s.act = .entry ∧ s.business = true ∧ s.boundToKeep = true }

/-- Čl. 389 st. 1, only the entry in a business paper. -/
def entry389 : Norm Case Punishment :=
  { forgery389 with scope := fun s => s.act = .entry ∧ s.business = true ∧ s.officialOrResponsible = true }

/-- The conflict stands where only the entry in business papers is compared. -/
theorem conflict_entry : GenuineConflict entry261 entry389 :=
  ⟨witness,
    ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl⟩, Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl⟩, .fine, trivial, fun h => h⟩,
    unsettled_within_act_of_incomparable rfl
      (not_moreSpecific_of (t := trader) ⟨rfl, rfl, rfl⟩ (fun h => Bool.noConfusion h.2.2))
      (not_moreSpecific_of (t := voluntaryRecord) ⟨rfl, rfl, rfl⟩ (fun h => Bool.noConfusion h.2.2))
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-- Čl. 261 st. 1, only the signature on a business paper. -/
def signature261 : Norm Case Punishment :=
  { books261 with scope := fun s => s.act = .signature ∧ s.business = true }

/-- Čl. 389 st. 1, only the signature on a business paper. -/
def signature389 : Norm Case Punishment :=
  { forgery389 with scope := fun s => s.act = .signature ∧ s.business = true ∧ s.officialOrResponsible = true }

/-- For the signature alone, business papers compared apart from official ones, čl. 389 st. 1 is the special rule. -/
theorem settled_signature_if_divided : Settled signature389 signature261 :=
  settled_specialis_within_act rfl rfl rfl
    ⟨fun _ h => ⟨h.1, h.2.1⟩, { trader with act := .signature }, ⟨rfl, rfl⟩, fun h => Bool.noConfusion h.2.2⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- Čl. 389 st. 1 for entries, if whoever must keep the books were a responsible person. -/
def entry389Wide : Norm Case Punishment :=
  { forgery389 with scope := fun s => s.act = .entry ∧ s.business = true ∧ (s.officialOrResponsible = true ∨ s.boundToKeep = true) }

/-- Not taken: on that reading čl. 261 st. 1 is the special rule for entries and prevails. -/
theorem settled_entry_if_keeper_responsible : Settled entry261 entry389Wide :=
  settled_specialis_within_act rfl rfl rfl
    ⟨fun _ h => ⟨h.1, h.2.1, Or.inr h.2.2⟩, voluntaryRecord, ⟨rfl, rfl, Or.inl rfl⟩, fun h => Bool.noConfusion h.2.2⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-! ## Were they two offences

Čl. 54 st. 1: 'Ako je počinitelj jednom radnjom ili s više radnji počinio više krivičnih djela za koja mu se istovremeno sudi, sud će najprije
utvrditi kazne za svako od tih krivičnih djela …'. -/

/-- A sentence determined for one of two offences: `first` tells whether it is the one for `books261`. -/
structure Fixing where
  first : Bool
  punishment : Punishment

/-- `books261`, bounding only the sentence for its own offence. -/
def firstIfTwo : Norm Case Fixing :=
  { source := books261.source
    scope := books261.scope
    deontic := .permission fun _ f => f.first = true ∧ fineOrPrisonTo 36 f.punishment }

/-- `forgery389`, bounding only the sentence for its own offence. -/
def secondIfTwo : Norm Case Fixing :=
  { source := forgery389.source
    scope := forgery389.scope
    deontic := .duty fun s f => f.first = false → prisonFromTo (if s.mitigated then 1 else 6) 60 f.punishment }

/-- On the reading not taken nothing collides. -/
theorem no_collision_if_two (s : Case) : ¬ Collide firstIfTwo secondIfTwo s := by
  intro ⟨_, _, _, ⟨h, _⟩, hn⟩
  exact hn fun h' => Bool.noConfusion (h.symm.trans h')

end BihLaw.Findings.Bih2263
