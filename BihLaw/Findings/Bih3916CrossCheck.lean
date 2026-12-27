import BihLaw.Defeasible

/-!
# BIH-3916, blind cross-check (MH-2608)

Independent second formalization, from the claim and the corpus text only: limited liability companies merge by
acquisition ("спајање уз припајање"). Must the draft contract have been published for the merger to be entered?

**The texts.** Закон о привредним друштвима (ZPD):

* čl. 379, for joint-stock companies: the draft "доставља се регистру пословних субјеката и објављује се у складу са законом
  којим се уређује регистрација пословних субјеката".
* čl. 394 st. 1: "На спајање уз припајање друштава са ограниченом одговорношћу примјењују се одредбе овог закона о спајању уз
  припајање акционарског друштва, ако овим законом није другачије уређено."
* čl. 395 st. 1, which regulates it otherwise: "У припреми скупштине чланова управни одбор или директор друштава са
  ограниченом одговорношћу која учествују у спајању уз припајање није дужан да достави регистру пословних субјеката нацрт
  уговора о спајању уз припајање и не објављује га у складу са законом којим се уређује регистрација пословних субјеката."
* čl. 389 st. 1: both companies file the application "у складу са законом којим се уређује регистрација пословних субјеката".

Zakon o registraciji poslovnih subjekata u Republici Srpskoj (ZRPS):

* čl. 53 st. 1: "Uz prijavu za upis u registar spajanja uz pripajanje poslovnog subjekta podnose se sljedeće isprave: … g)
  dokaz o objavljivanju nacrta ugovora o spajanju uz pripajanje." (tač. g in the words of 15/16 čl. 25)
* čl. 2 tač. b: the entities entered are "privredna društva i druga pravna lica …"; čl. 4: all forms of companies.
* čl. 13 st. 1 and 3: the court checks that the required documents are filed and refuses the application if not.
* čl. 53 st. 4 frees a parent with 90 % from other documents, on the condition that the draft was published: no exception
  to tač. g. čl. 54a has its own list for cross-border mergers. čl. 5 st. 4 sends to special laws only matters the ZRPS
  does not regulate.

**Not settled.** ZPD čl. 395 st. 1 is the narrower rule (limited liability companies only) and the earlier one (in force
since 8 January 2009, ZPD čl. 446); the ZRPS is the general rule and the later one (1 December 2013, ZRPS čl. 91; tač. g
rewritten in 2016). Specialis and posterior point opposite ways.
-/

namespace BihLaw.Findings.Bih3916CrossCheck

/-- The companies that take part in the merger. -/
inductive Participants where
  /-- all are limited liability companies (ZPD čl. 394, 395) -/
  | limitedLiability
  /-- all are joint-stock companies (ZPD čl. 375 and following) -/
  | jointStock
  /-- both forms (ZPD čl. 396) -/
  | mixed
  | otherEntities
  deriving DecidableEq

/-- A merger by acquisition that the companies carry through to its entry, as ZPD čl. 389 st. 1 requires. -/
structure Merger where
  participants : Participants
  /-- a cross-border merger has its own rules (ZPD čl. 416a and following, ZRPS čl. 54a) -/
  crossBorder : Bool

/-- What the companies do with the draft contract and the application. -/
structure Conduct where
  draftPublished : Bool
  proofEnclosed : Bool

/-- ZPD čl. 395 st. 1: the draft need not be published, so the merger may be carried through without it. The words "не
објављује га" may even forbid publication; the weaker reading is enough. -/
def draftUnpublished : Norm Merger Conduct where
  source :=
    { jurisdiction := .rs, rank := .law, act := "Закон о привредним друштвима"
      gazette := "Službeni glasnik Republike Srpske 127/08, 58/09, 100/11, 67/13, 100/17, 82/19, 17/23, 45/25"
      article := "čl. 395 st. 1" }
  enacted := 20090108
  scope m := m.participants = .limitedLiability ∧ m.crossBorder = false
  deontic := .permission fun _ c => c.draftPublished = false

/-- ZRPS čl. 53 st. 1 tač. g, for every business entity. A proof of publication can be enclosed only if the draft was
published. -/
def proofOfPublication : Norm Merger Conduct where
  source :=
    { jurisdiction := .rs, rank := .law, act := "Zakon o registraciji poslovnih subjekata u Republici Srpskoj"
      gazette := "Službeni glasnik Republike Srpske 67/13, 15/16, 84/19, 1/26"
      article := "čl. 53 st. 1 tač. g" }
  enacted := 20131201
  scope m := m.crossBorder = false
  deontic := .duty fun _ c => c.proofEnclosed = true ∧ c.draftPublished = true

theorem special : PrevailsBy .specialis draftUnpublished proofOfPublication :=
  ⟨rfl, rfl, fun _ h => h.2, ⟨.jointStock, false⟩, rfl, by simp [draftUnpublished]⟩

theorem later : PrevailsBy .posterior proofOfPublication draftUnpublished := by
  refine ⟨rfl, rfl, ?_, ?_, ?_⟩ <;> simp [draftUnpublished, proofOfPublication]

/-- Two limited liability companies of Republika Srpska. -/
def witness : Merger := ⟨.limitedLiability, false⟩

/-- One limited liability company is merged into another. Their directors, as ZPD čl. 395 st. 1 allows, do not publish the
draft and send it to each member (st. 2). The application for entry then lacks the proof ZRPS čl. 53 st. 1 tač. g asks for. -/
theorem conflict : GenuineConflict draftUnpublished proofOfPublication := by
  refine ⟨witness, ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩, Norm.applies_of_no_exceptions rfl rfl,
    ⟨false, false⟩, rfl, ?_⟩, unsettled_specialis_posterior special later⟩
  intro h
  exact absurd h.2 (by decide)

/-- Enclosing some paper does not help: whatever is done under the permission falls short of the duty. -/
theorem every_use_collides (c : Conduct) (h : c.draftPublished = false) :
    ¬ (c.proofEnclosed = true ∧ c.draftPublished = true) := by
  rw [h]; simp

/-- Control: joint-stock companies must publish (ZPD čl. 379), so čl. 395 st. 1 does not meet the duty there. -/
theorem no_conflict_joint_stock : ¬ GenuineConflictAt draftUnpublished proofOfPublication ⟨.jointStock, false⟩ :=
  fun h => absurd h.1.1.1.1 (by decide)

/-- The reading not taken: the proof is due only where a law orders publication. -/
def proofWhereDue : Norm Merger Conduct :=
  { proofOfPublication with scope := fun m => m.crossBorder = false ∧ m.participants ≠ .limitedLiability }

theorem no_conflict_if_only_where_due : ¬ GenuineConflict draftUnpublished proofWhereDue :=
  fun ⟨_, ⟨ha, hb, _⟩, _⟩ => hb.1.2 ha.1.1

end BihLaw.Findings.Bih3916CrossCheck
