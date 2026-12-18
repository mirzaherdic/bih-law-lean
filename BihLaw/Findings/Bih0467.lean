import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0467: the absorbed (or merged) taxpayer's unused tax loss: carried forward by the legal successor where taxation is continuous (FBiH Zakon o porezu na dobit čl. 25 st. 1 with čl. 26 st. 2 and čl. 27 st. 2) vs not usable by the successor (Pravilnik o primjeni Zakona o porezu na dobit čl. 50 st. 1 and 2)

Zakon o porezu na dobit (FBiH; Službene novine Federacije BiH 15/16, 15/20; the Tax Administration's unofficial
consolidation; 15/20 changed čl. 16, 18, 19 and 49 only; čl. 25 to 27 are the 15/16 text, in force since the eighth day
after its publication, čl. 62) and the Federal Minister of Finance's Pravilnik o primjeni Zakona o porezu na dobit
(Službene novine Federacije BiH 88/16, 11/17, 96/17, 94/19, 87/20, 33/22, 36/24, 84/24, 101/24, 43/25, 75/25, 39/26;
the Tax Administration's consolidation of 3 June 2026, corrected after a comparison with 88/16 and the eleven amending
rulebooks), adopted under čl. 60 st. 1 of the law. No amending rulebook touches čl. 50 (the amending
acts' instructions, read in MH-567, name čl. 1, 4, 12, 36, 41, 42, 47, 55, 57, 61, 62, 91, 93–95, 99, 101–119 and 121;
11/17 čl. 1, 38, 89, 92, 107, 110 and 118), so čl. 50 is the 88/16 text, in force since the eighth day after its
publication in 2016 (čl. 126). Formalized in MH-577.

Law čl. 25 st. 1: 'Ako se prilikom utvrđivanja osnovice poreza na dobit u poreznom bilansu iskaže porezni gubitak, tada
se taj porezni gubitak, iskazan u poreznom bilansu, može koristiti za umanjenje porezne osnovice u budućim obračunskim
periodima, a ne duže od pet godina.' St. 4: a loss arising outside the Federation is not recognised. čl. 26 st. 1:
status changes are 'spajanje, pripajanje, podjela, promjena oblika i prestanak društva'; st. 2: 'Prava i obaveze
spojenih, pripojenih ili podijeljenih obveznika preuzimaju pravni sljednici iz porezno-pravnog odnosa.' čl. 27 st. 2:
'Ukoliko postoji kontinuitet u oporezivanju prilikom spajanja, pripajanja, podjele i promjene oblika pravnog lica, te
obveznik nastavlja djelatnost, porezna obaveza se utvrđuje na način kao i da nije bilo statusne promjene.' St. 3:
continuity exists where the successor keeps the book values of the assets and liabilities taken over.
Rulebook čl. 50 st. 1: 'Porezni obveznik - pravni sljednik spojenih poreznih obveznika ne može koristiti porezni gubitak
poreznog obveznika koji je spojen kao umanjenje svoje buduće porezne osnovice.' St. 2: 'Porezni obveznik kojem se
pripaja drugi porezni obveznik, ne može koristiti porezni gubitak pripojenog kao umanjenje svoje buduće porezne
osnovice. …' St. 3: the same for division; st. 4: a change of form keeps the loss where the book values are kept.

Modelling choices.
* Situation: an FBiH taxpayer absorbed by or merged into another (the status change, as an enum); whether it had a tax
  loss shown in its tax balance, arising in the Federation, still within the five years of čl. 25; whether there is
  continuity of taxation (book values kept, čl. 27 st. 3) and the successor carries on the activity. Conduct: whether
  the successor deducts that loss from its tax base.
* Law: the permission of čl. 25 st. 1 is a right of the predecessor from the tax-legal relationship, which the successor
  takes over (čl. 26 st. 2); with continuity and continued activity the liability is determined as if there had been no
  status change (čl. 27 st. 2), and without the change the loss would be deductible. The law's permission is encoded
  with all these conditions, continuity included, so the claim does not rest on čl. 26 st. 2 alone.
* Readings: that a carried-forward tax loss is a 'right from the tax-legal relationship' within čl. 26 st. 2, and that
  čl. 27 st. 2 ('kao i da nije bilo statusne promjene') reaches the successor's use of the predecessor's loss. The law
  has no rule against loss trafficking. On a reading that excludes losses from both provisions there is no collision.
* Rulebook čl. 50 st. 1 and 2 are prohibitions ('ne može koristiti'), with no condition of continuity.
* Division (st. 3) is left out: the law's čl. 27 st. 2 names it too, but a loss split between several successors needs
  a rule on its split that neither text gives.
* Bylaw against law, neither yields: `unsettled_of_rank_ne`.
-/

namespace BihLaw.Findings.Bih0467

/-- The status change by which the predecessor's business passed to the successor. -/
inductive Change where
  /-- Spajanje: two or more taxpayers merge into a new one. -/
  | merger
  /-- Pripajanje: a taxpayer is absorbed by another. -/
  | absorption
  /-- Promjena oblika: a change of legal form. -/
  | changeOfForm
  deriving DecidableEq, Repr

/-- A status change of an FBiH taxpayer with an unused tax loss. -/
structure StatusChange where
  change : Change
  /-- The predecessor (the merged or absorbed taxpayer) showed a tax loss in its tax balance, arising in the Federation
  (law čl. 25 st. 1 and 4), still within the five years of čl. 25 st. 1–3. -/
  usableLoss : Bool
  /-- Continuity of taxation: the successor keeps the book values of the assets and liabilities (law čl. 27 st. 3). -/
  continuity : Bool
  /-- The successor carries on the activity (law čl. 27 st. 2). -/
  continuesActivity : Bool
  deriving Repr

/-- What the successor does in its tax balance. -/
structure Conduct where
  /-- It deducts the predecessor's tax loss from its tax base. -/
  deductsPredecessorLoss : Bool
  deriving DecidableEq, Repr

def lawSrc (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o porezu na dobit",
    gazette := "Službene novine Federacije BiH 15/16, 15/20", article }

def rulebookSrc (article : String) : Source :=
  { jurisdiction := .fbih, rank := .bylaw, act := "Pravilnik o primjeni Zakona o porezu na dobit",
    gazette := "Službene novine Federacije BiH 88/16, 11/17, 96/17, 94/19, 87/20, 33/22, 36/24, 84/24, 101/24, 43/25, 75/25, 39/26",
    article }

/-- Merger or absorption (law čl. 26 st. 2: 'spojenih, pripojenih'). -/
def mergerOrAbsorption (s : StatusChange) : Prop := s.change = .merger ∨ s.change = .absorption

/-- Law čl. 27 st. 2 with čl. 26 st. 2 and čl. 25 st. 1: "Ukoliko postoji kontinuitet u oporezivanju prilikom spajanja,
pripajanja, podjele i promjene oblika pravnog lica, te obveznik nastavlja djelatnost, porezna obaveza se utvrđuje na
način kao i da nije bilo statusne promjene."; "Prava i obaveze spojenih, pripojenih ili podijeljenih obveznika
preuzimaju pravni sljednici iz porezno-pravnog odnosa."; "… taj porezni gubitak, iskazan u poreznom bilansu, može
koristiti za umanjenje porezne osnovice u budućim obračunskim periodima, a ne duže od pet godina."

Conditions encoded: merger or absorption; the predecessor's loss shown in its tax balance, arising in the Federation,
within five years; continuity of taxation; the successor carries on the activity. Allowed: the successor deducts the
loss. -/
def successorMayDeduct : Norm StatusChange Conduct :=
  { source := lawSrc "čl. 27 st. 2"
    scope := fun s => mergerOrAbsorption s ∧ s.usableLoss = true ∧ s.continuity = true ∧ s.continuesActivity = true
    deontic := .permission fun _ c => c.deductsPredecessorLoss = true }

/-- Rulebook čl. 50 st. 2: "Porezni obveznik kojem se pripaja drugi porezni obveznik, ne može koristiti porezni gubitak
pripojenog kao umanjenje svoje buduće porezne osnovice."

Conditions encoded: absorption; the absorbed taxpayer had a tax loss. Compliant: the absorbing taxpayer does not deduct
it. -/
def noLossAfterAbsorption : Norm StatusChange Conduct :=
  { source := rulebookSrc "čl. 50 st. 2"
    scope := fun s => s.change = .absorption ∧ s.usableLoss = true
    deontic := .duty fun _ c => c.deductsPredecessorLoss = false }

/-- Rulebook čl. 50 st. 1: "Porezni obveznik - pravni sljednik spojenih poreznih obveznika ne može koristiti porezni
gubitak poreznog obveznika koji je spojen kao umanjenje svoje buduće porezne osnovice."

Conditions encoded: merger; the merged taxpayer had a tax loss. Compliant: the successor does not deduct it. -/
def noLossAfterMerger : Norm StatusChange Conduct :=
  { source := rulebookSrc "čl. 50 st. 1"
    scope := fun s => s.change = .merger ∧ s.usableLoss = true
    deontic := .duty fun _ c => c.deductsPredecessorLoss = false }

/-- Witness: company A, with an unused 2023 loss, absorbed in 2025 by company B, which keeps A's book values and carries
on its activity. -/
def witness : StatusChange :=
  { change := .absorption, usableLoss := true, continuity := true, continuesActivity := true }

/-- The same with a merger of A and C into a new company D. -/
def mergerWitness : StatusChange :=
  { change := .merger, usableLoss := true, continuity := true, continuesActivity := true }

theorem collide : Collide successorMayDeduct noLossAfterAbsorption witness :=
  ⟨Norm.applies_of_no_exceptions rfl ⟨Or.inr rfl, rfl, rfl, rfl⟩, Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩,
    ⟨⟨true⟩, rfl, fun h => Bool.noConfusion h⟩⟩

/-- The witness in words: company A, an FBiH taxpayer, showed a tax loss of 200.000,00 KM in its 2023 tax balance and
has not used it. In 2025 it is absorbed by company B, which keeps A's book values of assets and liabilities
(continuity, law čl. 27 st. 3) and carries on A's activity. Under the law the right to carry the loss forward
(čl. 25 st. 1) passes to B (čl. 26 st. 2) and B's liability is determined as if there had been no absorption
(čl. 27 st. 2), so B may deduct A's loss within the five years. Rulebook čl. 50 st. 2 forbids B to use it. The
rulebook forbids what the law allows. It is a bylaw of the law and neither yields, so no reconciling rule decides
(*lex superior* names the law). -/
theorem conflict : GenuineConflict successorMayDeduct noLossAfterAbsorption :=
  ⟨witness, collide, unsettled_of_rank_ne (fun h => Rank.noConfusion h) (fun h => h) (fun h => h)⟩

/-- The merger case: companies A and C merge into a new company D, which keeps their book values and carries on their
activities; rulebook čl. 50 st. 1 forbids D to use A's loss. -/
theorem conflict_merger : GenuineConflict successorMayDeduct noLossAfterMerger :=
  ⟨mergerWitness, ⟨Norm.applies_of_no_exceptions rfl ⟨Or.inl rfl, rfl, rfl, rfl⟩,
      Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩, ⟨⟨true⟩, rfl, fun h => Bool.noConfusion h⟩⟩,
    unsettled_of_rank_ne (fun h => Rank.noConfusion h) (fun h => h) (fun h => h)⟩

/-- Control: without continuity of taxation (the successor revalues the assets, law čl. 27 st. 4) the law's permission
as encoded does not govern; nothing collides. The claim rests on continuity. -/
theorem no_collision_without_continuity (s : StatusChange) (h : s.continuity = false) :
    ¬ Collide successorMayDeduct noLossAfterAbsorption s := by
  intro ⟨⟨⟨_, _, hc, _⟩, _⟩, _, _⟩
  rw [h] at hc
  exact Bool.noConfusion hc

/-- Control: a change of legal form is under neither prohibition (the rulebook's čl. 50 st. 4 keeps the loss). -/
theorem no_collision_change_of_form (s : StatusChange) (h : s.change = .changeOfForm) :
    ¬ Collide successorMayDeduct noLossAfterAbsorption s ∧ ¬ Collide successorMayDeduct noLossAfterMerger s := by
  constructor
  · intro ⟨_, ⟨⟨ha, _⟩, _⟩, _⟩
    rw [h] at ha
    exact Change.noConfusion ha
  · intro ⟨_, ⟨⟨hm, _⟩, _⟩, _⟩
    rw [h] at hm
    exact Change.noConfusion hm

end BihLaw.Findings.Bih0467
