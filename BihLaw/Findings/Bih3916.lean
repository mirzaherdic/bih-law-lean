import BihLaw.Defeasible

/-!
# BIH-3916: merger of limited liability companies: the draft contract is not published, but proof of its publication must be filed

Republika Srpska. Formalized in MH-2602.

**Company law** (Закон о привредним друштвима, Službeni glasnik Republike Srpske 127/08 to 45/25)
* čl. 395 st. 1: 'У припреми скупштине чланова управни одбор или директор друштава са ограниченом одговорношћу која учествују у спајању уз припајање није дужан да достави
  регистру пословних субјеката нацрт уговора о спајању уз припајање и не објављује га у складу са законом којим се уређује регистрација пословних субјеката.'
* čl. 379: for joint-stock companies the draft is filed and published. Čl. 394 st. 1 applies those rules to limited liability companies 'ако овим законом није другачије уређено',
  and čl. 395 st. 1 provides otherwise. Čl. 396 keeps mergers with a joint-stock company under the rules for joint-stock companies.

**Registration law** (Zakon o registraciji poslovnih subjekata u Republici Srpskoj, Službeni glasnik Republike Srpske 67/13, 15/16, 84/19, 1/26)
* čl. 53 st. 1: 'Uz prijavu za upis u registar spajanja uz pripajanje poslovnog subjekta podnose se sljedeće isprave: … g) dokaz o objavljivanju nacrta ugovora o spajanju uz
  pripajanje.' Čl. 2 and 4: every company is a 'poslovni subjekt'. Čl. 11 st. 2 b: an entry needs all prescribed documents.
* čl. 53 st. 4 has the 90 % merger of companies with 'udjela/akcija' in mind, so also limited liability companies, and there too the draft is to be 'objavljen'.
* čl. 54 st. 1 reserves another law for a merger by formation; čl. 53 has no such words.

**Priority.** Čl. 395 st. 1 is narrower (only limited liability companies) and of 127/08, in force on 8 January 2009 (published on 31 December 2008). Point g has its words from 15/16 čl. 25,
published on 29 February 2016 and in force on the eighth day; until then it asked for proof that a notice of the start of the procedure was published. So *specialis* points to the
company law and *posterior* to the registration law. Čl. 395 st. 1 refers to the registration law only to name the publication it leaves out; that is no clause giving way to it.

**Readings not taken.** Point g limited to mergers whose draft must be published (`no_collision_if_only_where_due`): its text has no such words, while čl. 48 st. 1 a of the same law has
('u skladu sa zakonom').
-/

namespace BihLaw.Findings.Bih3916

open BihLaw

/-- A merger by acquisition for whose entry in the register the companies apply. Entry is part of the situation: without it there is no merger.
Mergers of domestic companies only: a cross-border one has its own list of documents (čl. 54a of the registration law). -/
structure Merger where
  /-- every company in the merger is a 'друштво са ограниченом одговорношћу' (čl. 394, 395); otherwise a joint-stock company takes part -/
  onlyLimitedLiability : Bool
  deriving Repr

/-- What the companies do about the draft contract. -/
structure Conduct where
  published : Bool
  /-- proof of its publication is enclosed with the application -/
  proofEnclosed : Bool
  deriving Repr

/-- čl. 395 st. 1 (quoted above): the director need not publish the draft. Allowed: any conduct without publication. -/
def draftNotPublished : Norm Merger Conduct :=
  { source := { jurisdiction := .rs, rank := .law, act := "Закон о привредним друштвима",
                gazette := "Službeni glasnik Republike Srpske 127/08, 58/09, 100/11, 67/13, 100/17, 82/19, 17/23, 45/25", article := "čl. 395 st. 1" }
    enacted := 20090108
    scope := fun m => m.onlyLimitedLiability = true
    deontic := .permission fun _ c => c.published = false }

/-- čl. 53 st. 1 tač. g (quoted above), for every merger by acquisition of a 'poslovni subjekt'. There can be proof of publication only if the draft was published. -/
def proofOfPublication : Norm Merger Conduct :=
  { source := { jurisdiction := .rs, rank := .law, act := "Zakon o registraciji poslovnih subjekata u Republici Srpskoj",
                gazette := "Službeni glasnik Republike Srpske 67/13, 15/16, 84/19, 1/26", article := "čl. 53 st. 1 tač. g" }
    enacted := 20160308
    scope := fun _ => True
    deontic := .duty fun _ c => c.published = true ∧ c.proofEnclosed = true }

/-- One limited liability company merges into another. -/
def witness : Merger := { onlyLimitedLiability := true }

theorem unsettled : ¬ Settled draftNotPublished proofOfPublication ∧ ¬ Settled proofOfPublication draftNotPublished :=
  unsettled_specialis_posterior
    ⟨rfl, rfl, fun _ _ => trivial, { onlyLimitedLiability := false }, trivial, fun h => Bool.noConfusion h⟩
    ⟨rfl, rfl, by decide, by decide, by decide⟩

/-- **The conflict.** Two limited liability companies merge and, as čl. 395 st. 1 allows, do not publish the draft. Their application for entry then lacks the proof that point g asks for
with every such application. -/
theorem conflict : GenuineConflict draftNotPublished proofOfPublication :=
  ⟨witness, ⟨Norm.applies_of_no_exceptions rfl rfl, Norm.applies_of_no_exceptions rfl trivial, ⟨false, false⟩, rfl,
    fun h => Bool.noConfusion h.1⟩, unsettled⟩

/-! ## Controls -/

/-- Point g read as asking for the proof only where the draft must be published (čl. 379, 396). -/
def proofOnlyWhereDue : Norm Merger Conduct :=
  { proofOfPublication with scope := fun m => m.onlyLimitedLiability = false }

theorem no_collision_if_only_where_due (m : Merger) : ¬ Collide draftNotPublished proofOnlyWhereDue m :=
  fun ⟨ha, hb, _⟩ => Bool.noConfusion (ha.1.symm.trans hb.1)

/-- With a joint-stock company in the merger čl. 395 does not apply. -/
theorem no_collision_with_joint_stock (m : Merger) (h : m.onlyLimitedLiability = false) : ¬ Collide draftNotPublished proofOfPublication m :=
  fun ⟨ha, _⟩ => Bool.noConfusion (ha.1.symm.trans h)

end BihLaw.Findings.Bih3916
