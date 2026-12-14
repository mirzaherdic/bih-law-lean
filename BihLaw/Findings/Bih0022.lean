import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0022: the death penalty in the RS Constitution vs Protocol 13 (BiH Constitution čl. II st. 2)

Ustav Republike Srpske čl. 11 st. 2 lets the death penalty be prescribed and imposed,
exceptionally, for the most serious forms of grave criminal offences. Protocol 13 to the
European Convention (ratified by BiH, Službeni glasnik BiH – Međunarodni ugovori 8/03) abolishes
it in all circumstances, and the BiH Constitution makes the Convention and its protocols directly
applicable throughout BiH with priority over all other law (čl. II st. 2), binds every court and
authority in the entities to them (čl. II st. 6) and makes the entities comply fully with it
(čl. III st. 3 tač. b).
-/

namespace BihLaw.Findings.Bih0022

/-- The legislatures and courts whose acts the norms speak about. BiH consists of the two
entities (BiH Constitution čl. I st. 3); Brčko District and the state complete the list, so every
value is inside BiH. -/
inductive Order where
  | state
  | fbih
  | rs
  | brcko
  deriving Repr, DecidableEq

/-- A case in which a legislature prescribes, or a court imposes, a penalty for an offence. -/
structure Case where
  /-- Whose legislature prescribes or whose court imposes the penalty. -/
  order : Order
  /-- The offence is one of 'najteži oblici teških krivičnih djela' (RS čl. 11 st. 2). -/
  gravestFormOfGraveOffence : Bool
  /-- The case is an exceptional one ('izuzetno', RS čl. 11 st. 2). -/
  exceptional : Bool
  /-- The act was committed in time of war or of imminent threat of war (the exception
  Protocol 6 čl. 2 allowed and Protocol 13 removes). -/
  wartime : Bool
  deriving Repr

/-- The conduct: whether the death penalty is prescribed or imposed ('propisati i izreći'). -/
structure Conduct where
  deathPenalty : Bool
  deriving Repr

def rsSource : Source :=
  { jurisdiction := .rs, rank := .constitution, act := "Ustav Republike Srpske",
    gazette := "Službeni glasnik Republike Srpske 21/92 – prečišćeni tekst, 28/94, 8/96, 13/96, 15/96, 16/96, 21/96, 21/02, 26/02, 30/02, 31/02, 69/02, 31/03, 98/03, 115/05, 117/05",
    article := "čl. 11 st. 2" }

def protocol13Source : Source :=
  { jurisdiction := .state, rank := .law,
    act := "Protokol 13. Evropske konvencije o zaštiti ljudskih prava i osnovnih sloboda, koji se odnosi na ukidanje smrtne kazne u svim okolnostima, applied through Ustav Bosne i Hercegovine čl. II st. 2, st. 6 and čl. III st. 3 tač. b",
    gazette := "Službeni glasnik BiH – Međunarodni ugovori 8/03; Ustav BiH: Aneks 4 Općeg okvirnog sporazuma, Amandman I: Službeni glasnik BiH 25/09",
    article := "Protokol 13 čl. 1, čl. 2" }

/-- RS čl. 11 st. 2: "Smrtna kazna može se izuzetno propisati i izreći samo za najteže oblike
teških krivičnih djela."

Conditions encoded: the act is one of RS (the RS Constitution governs the RS legislature and
courts), the offence is among the most serious forms of grave criminal offences ('samo za najteže
oblike teških krivičnih djela'), and the case is exceptional ('izuzetno'). The article names no
other condition; in particular it does not limit the penalty to time of war. What it allows is
prescribing and imposing the death penalty. -/
def rsDeathPenalty : Permission Case Conduct :=
  { source := rsSource
    applies := fun s => s.order = .rs ∧ s.gravestFormOfGraveOffence = true ∧ s.exceptional = true
    allows := fun _ c => c.deathPenalty = true }

/-- Protocol 13 čl. 1: "Smrtna kazna se ukida. Niko neće biti osuđen na ovakvu kaznu niti
pogubljen."; čl. 2: "Ne može se derogirati niti jedna odredba iz ovog protokola po članu 15.
Konvencije."; čl. 3: no reservations; čl. 5: čl. 1-4 are additional articles of the Convention.
BiH Constitution čl. II st. 2: the rights and freedoms of the Convention "i u njenim protokolima se
direktno primjenjuju u Bosni i Hercegovini. Ovi akti imaju prioritet nad svim ostalim zakonima.";
čl. II st. 6: all courts and authorities, including those acting within the entities, apply them.

Conditions encoded: none beyond the act being one of a legislature or court in BiH, which every
`Order` is. The Protocol applies in all circumstances: in peace and in war (no derogation), for
every offence. The death penalty is unlawful conduct. -/
def protocol13 : Duty Case Conduct :=
  { source := protocol13Source
    applies := fun _ => True
    compliant := fun _ c => c.deathPenalty = false }

/-- Witness: the National Assembly of RS prescribes (or an RS court imposes) the death penalty,
in a case it treats as exceptional, for the gravest form of a grave criminal offence (say,
aggravated murder) committed in peacetime. RS čl. 11 st. 2 allows exactly this; Protocol 13
čl. 1, directly applicable in RS with priority under BiH čl. II st. 2, forbids it. -/
theorem conflict : PermissionConflict rsDeathPenalty protocol13 :=
  ⟨⟨.rs, true, true, false⟩, ⟨true⟩, ⟨rfl, rfl, rfl⟩, trivial, rfl, by simp [protocol13]⟩

/-- The same holds for an act committed in time of war: unlike Protocol 6 čl. 2, Protocol 13
leaves no wartime exception, so every case RS čl. 11 st. 2 permits is a conflict. -/
theorem conflict_everywhere (s : Case) (_ : rsDeathPenalty.applies s) :
    ∃ c, rsDeathPenalty.allows s c ∧ ¬ protocol13.compliant s c :=
  ⟨⟨true⟩, rfl, by simp [protocol13]⟩

/-! ## As a genuine conflict (MH-261)

The same two norms in `BihLaw.Defeasible`, with one piece of priority data: BiH Constitution
čl. II st. 2, "Ovi akti imaju prioritet nad svim ostalim zakonima", gives the Convention and its
protocols priority over the law of the entities (with čl. III st. 3 tač. b, under which the BiH
Constitution supersedes entity constitutional provisions not in accordance with it). -/

def rsNorm : Norm Case Conduct := rsDeathPenalty.toNorm

def protocol13Norm : Norm Case Conduct :=
  { protocol13.toNorm with outranks := fun src => src.jurisdiction ≠ .state }

/-- RS and the state are different legal orders, so neither *lex specialis* nor *lex posterior*
reconciles the two, and, as encoded here, neither norm gives way to the other: the collision
`conflict` proves is genuine.

MH-267 (cross-check): this leaves out RS čl. 49 st. 3 ("U slučaju različitosti u odredbama o pravima
i slobodama između Ustava Republike Srpske i Ustava Bosne i Hercegovine, primjenjuju se one odredbe
koje su za pojedinca povoljnije."). Encoded as a `yields` clause of the RS norm, it settles the
collision in favour of the BiH provision (`BihLaw.Findings.Bih0022CrossCheck.settled`,
`not_genuine`). Whether such a clause reconciles, or only decides as *lex superior* does, is the open
question that keeps the finding a candidate (see the finding's explanation). -/
theorem genuine : GenuineConflict rsNorm protocol13Norm := by
  obtain ⟨s, hc⟩ := (permissionConflict_iff _ _).1 conflict
  exact ⟨s, hc, unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) (fun h => h) (fun h => h)⟩

/-- Lean also tells which norm an RS court must apply: Protocol 13, by the priority clause of
čl. II st. 2 (*lex superior*); RS čl. 11 st. 2 is unconstitutional where it allows the penalty,
which is the defect the finding reports. -/
theorem protocol13_applies (s : Case) (hs : rsDeathPenalty.applies s) :
    Prevails protocol13Norm rsNorm s := by
  have hrs : Jurisdiction.rs ≠ Jurisdiction.state := fun h => Jurisdiction.noConfusion h
  have hord : ¬ SameOrder rsNorm protocol13Norm := fun h => hrs h
  refine ⟨Norm.applies_of_no_exceptions rfl trivial, Norm.applies_of_no_exceptions rfl hs,
    ⟨.superior, Or.inr (Or.inr hrs), fun h => h⟩, ?_⟩
  intro β hp
  cases β with
  | specialis => exact hord hp.1
  | posterior => exact hord hp.1
  | express =>
    cases hp with
    | inl h => exact h
    | inr h => exact hord h.2.1
  | superior =>
    obtain ⟨h, _⟩ := hp
    rcases h with ⟨h, _⟩ | ⟨h, _⟩ | h
    · exact hord h
    · exact hrs h
    · exact h

end BihLaw.Findings.Bih0022
