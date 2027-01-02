import BihLaw.Defeasible

/-!
# BIH-4051, cross-check (MH-3937)

Second formalization, made from the claim and the two acts alone (`docs/method/cross-check.md`).

RS Zakon o suzbijanju korupcije, organizovanog i najtežih oblika privrednog kriminala, čl. 17: the rulebook on the use
of the fund for special operations is an official secret. Ustav Republike Srpske čl. 109 st. 2: general acts of state
bodies are published in the official gazette before they enter into force.

Changed after the comparison with the first module: as first committed, that the rulebook is a general act was a plain
fact of the situation (`general`, true in the witness), so `conflict` had no hypothesis. The Constitution does not define
'opšti akti', so that hid a question only a court can decide. It is now an open term, as in the first module. The rest is
as written blind.
-/

namespace BihLaw.Findings.Bih4051CrossCheck

/-- A written act of a body of Republika Srpska. -/
structure Act where
  /-- It is made by a state body ('državnih organa'). -/
  byStateBody : Bool
  /-- It has effect outside the body that made it. Used only by the reading not taken. -/
  externalEffect : Bool
  /-- It is the 'посебни правилник' on the fund (law čl. 17 st. 1). -/
  fundRulebook : Bool
  /-- Days since the law entered into force (1. 7. 2016, čl. 35). -/
  daysSinceLaw : Nat

/-- What the Chief Republic Prosecutor does with it. -/
structure Conduct where
  issued : Bool
  inForce : Bool
  /-- Its text is printed in the official gazette before it enters into force. -/
  published : Bool

def law (article : String) : Source where
  jurisdiction := .rs
  rank := .law
  act := "Zakon o suzbijanju korupcije, organizovanog i najtežih oblika privrednog kriminala"
  gazette := "Službeni glasnik Republike Srpske 39/16, 91/17"
  article := article

def ustav (article : String) : Source where
  jurisdiction := .rs
  rank := .constitution
  act := "Ustav Republike Srpske"
  gazette := "Službeni glasnik Republike Srpske 21/92 – prečišćeni tekst, 28/94, 8/96, 13/96, 15/96, 16/96, 21/96, 21/02, 26/02, 30/02, 31/02, 69/02, 31/03, 98/03, 115/05, 117/05, 48/11"
  article := article

/-- Čl. 17 st. 1: 'Посебно одјељење тужилаштва посједује благајну за посебне оперативне послове, чије се коришћење
уређује посебним правилником који доноси главни републички јавни тужилац'; čl. 31 tač. 3: it is made 'у року од 90 дана
од ступања на снагу овог закона'. So after that time there must be a rulebook, and it must be in force, since one that is
not governs no use of the fund. St. 2: 'Правилник из става 1. овог члана представља службену тајну', the rulebook itself
and not some data in it. An official secret is not made public (Krivični zakonik čl. 123 tač. 12, 323 st. 1, 2). -/
def secretRulebook : Norm Act Conduct where
  source := law "čl. 17 st. 1, 2, čl. 31 tač. 3"
  enacted := 20160701
  scope := fun s => s.fundRulebook = true ∧ 90 < s.daysSinceLaw
  deontic := .duty fun _ c => c.issued = true ∧ c.inForce = true ∧ c.published = false

/-- 'opšti akti državnih organa' (Ustav čl. 109 st. 2). -/
def generalAct : OpenTerm Act where
  term := "opšti akti državnih organa"
  source := ustav "čl. 109 st. 2"
  decidedBy := "the Constitutional Court of Republika Srpska (Constitution čl. 115)"
  why := "the Constitution does not say whether a rulebook that binds only the staff of one department is a general act"

/-- Čl. 109 st. 2: 'Prije stupanja na snagu, zakoni, drugi propisi i opšti akti državnih organa objavljuju se u
odgovarajućem službenom glasilu.' The paragraph has no exception; the one in st. 1 ('iz naročito opravdanih razloga') is
about the eight days only. -/
def publication : Norm Act Conduct where
  source := ustav "čl. 109 st. 2"
  scope := fun s => generalAct.Holds s ∧ s.byStateBody = true
  deontic := .duty fun _ c => c.inForce = true → c.published = true

/-- The rulebook on the fund, 200 days after the law entered into force. It governs every use of the
fund, which speaks for a general act. The prosecutor's office is a state body: 'Javno tužilaštvo je samostalan državni organ' (Ustav čl. 128 st. 1). -/
def witness : Act where
  byStateBody := true
  externalEffect := false
  fundRulebook := true
  daysSinceLaw := 200

/-- The Chief Republic Prosecutor must have the rulebook in force and keep it secret; the Constitution lets no general
act of a state body enter into force unpublished. This needs that the rulebook is such an act. Ranks differ and neither text gives way, so nothing settles it. -/
theorem conflict (h : generalAct.Holds witness) : GenuineConflict secretRulebook publication := by
  refine ⟨witness, ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, by decide⟩,
    Norm.applies_of_no_exceptions rfl ⟨h, rfl⟩, ?_⟩, unsettled_of_rank_ne (by decide) id id⟩
  intro c ⟨⟨_, h1, h2⟩, h3⟩
  exact Bool.noConfusion (h2.symm.trans (h3 h1))

/-- The Constitution is the norm to apply (čl. 108 st. 1); that does not cure the law. -/
theorem constitution_prevails (h : generalAct.Holds witness) : Prevails publication secretRulebook witness :=
  (superior_beats_posterior (show SameOrder publication secretRulebook from rfl) (by decide) id id
    (Norm.applies_of_no_exceptions rfl ⟨h, rfl⟩)
    (Norm.applies_of_no_exceptions rfl ⟨rfl, by decide⟩)).2

/-! ## Controls: the readings not taken -/

/-- If the rulebook is no general act, the Constitution does not ask for its publication. -/
theorem no_collision_if_no_general_act (s : Act) (h : ¬ generalAct.Holds s) : ¬ Collide secretRulebook publication s :=
  fun hc => h hc.2.1.1.1

/-- If 'opšti akti' meant only acts with effect outside the body, the internal rulebook would be free and nothing would
collide. The Constitution has no such words: it names 'drugi propisi' and beside them every 'opšti akt' of a state body. -/
theorem no_collision_if_external_only (s : Act) (h : s.externalEffect = false) :
    ¬ Collide secretRulebook
      { publication with scope := fun s => publication.scope s ∧ s.externalEffect = true } s :=
  fun hc => Bool.noConfusion (h.symm.trans hc.2.1.1.2)

/-- If it were enough to issue the rulebook and never put it into force, both could be kept. Then it would not govern the
use of the fund, which st. 1 wants. -/
theorem no_clash_if_issuing_enough (s : Act) :
    ¬ Collide { secretRulebook with deontic := .duty fun _ c => c.issued = true ∧ c.published = false }
      publication s :=
  fun hc => hc.2.2 ⟨true, false, false⟩ ⟨⟨rfl, rfl⟩, fun h => Bool.noConfusion h⟩

/-- Without st. 2 a published rulebook keeps both. -/
theorem no_clash_without_secrecy (s : Act) :
    ¬ Collide { secretRulebook with deontic := .duty fun _ c => c.issued = true ∧ c.inForce = true }
      publication s :=
  fun hc => hc.2.2 ⟨true, true, true⟩ ⟨⟨rfl, rfl⟩, fun _ => rfl⟩

end BihLaw.Findings.Bih4051CrossCheck
