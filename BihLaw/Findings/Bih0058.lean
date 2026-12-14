import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0058: registration of collective agreements: every collective agreement and its amendments registered with the ministry (RS Zakon o radu čl. 255 st. 1) vs an employer-level agreement entered in the register only if the agreement itself provides for it (Pravilnik o registraciji kolektivnih ugovora čl. 2 st. 2)

Zakon o radu (Službeni glasnik Republike Srpske 1/16, 66/18, 91/21, 119/21, 112/23, 39/24, 28/26, 59/26;
the corpus's hand consolidation, MH-256) and the Minister's Правилник о регистрацији колективних уговора
(Službeni glasnik Republike Srpske 40/16), adopted under čl. 255 of the law. Formalized in MH-279.

The law: 'Kolektivni ugovori, kao i njihove izmjene i dopune, registruju se kod ministarstva' (čl. 255
st. 1), and the minister prescribes 'Sadržinu i postupak registracije' by rulebook (st. 2). The law
knows three kinds of collective agreement, the general, the special and the agreement at the employer
('Kolektivni ugovor se zaključuje kao opšti, posebni i kolektivni ugovor kod poslodavca', čl. 239 st. 1),
and čl. 255 st. 1 names them all. The rulebook, which prescribes 'поступак и начин уписа колективних
уговора у Регистар' (čl. 1), makes the entry of the general and special agreements mandatory before
publication (čl. 2 st. 1) and that of an agreement at the employer optional and conditional: it 'могу се
уписати у Регистар уколико је таква могућност предвиђена тим колективним уговором' (čl. 2 st. 2).

Witness: an employer and the representative union conclude an agreement at the employer (čl. 240 st. 4)
that says nothing about registration. The law requires it registered. The rulebook allows it to stay out
of the Register (entry is a 'may', and the condition for it fails), so the parties and the ministry who
leave it unregistered comply with the rulebook and breach the law (`conflict`). Read strictly, the
rulebook even forbids entering it, since the agreement provides no such possibility: then no conduct
honours both (`conflict_strict`).

Modelling choices.
* Registration with the ministry (law) is the entry in the Register (rulebook): the rulebook is the
  'pravilnik' of čl. 255 st. 2 (its preamble cites čl. 255), and it calls the entry of amendments
  'регистровање' (čl. 5 st. 2).
* The situation type is a concluded collective agreement (or amendment), with its kind and whether it
  provides for entry in the Register. Conduct: whether it is registered.
-/

namespace BihLaw.Findings.Bih0058

/-- The kinds of collective agreement (law čl. 239 st. 1). -/
inductive Kind where
  | general
  | special
  | atEmployer
  deriving Repr, DecidableEq

/-- A concluded collective agreement or amendment. -/
structure Agreement where
  kind : Kind
  /-- The agreement provides for the possibility of entry in the Register (rulebook čl. 2 st. 2). -/
  providesForEntry : Bool
  deriving Repr

def lawSource (article : String) : Source :=
  { jurisdiction := .rs, rank := .law, act := "Zakon o radu",
    gazette := "Službeni glasnik Republike Srpske 1/16, 66/18, 91/21, 119/21, 112/23, 39/24, 28/26, 59/26",
    article }

def rulebookSource (article : String) : Source :=
  { jurisdiction := .rs, rank := .bylaw, act := "Правилник о регистрацији колективних уговора",
    gazette := "Službeni glasnik Republike Srpske 40/16", article }

/-- Law čl. 255 st. 1: "Kolektivni ugovori, kao i njihove izmjene i dopune, registruju se kod
ministarstva." Read with čl. 239 st. 1: "Kolektivni ugovor se zaključuje kao opšti, posebni i kolektivni
ugovor kod poslodavca."

Conditions encoded: every collective agreement, of any kind. Compliant: it is registered. -/
def mustRegister : Norm Agreement Bool :=
  { source := lawSource "čl. 255 st. 1"
    scope := fun _ => True
    deontic := .duty fun _ registered => registered = true }

/-- Rulebook čl. 2 st. 2: "Колективни уговор код послодавца, као и његове измјене могу се уписати у
Регистар уколико је таква могућност предвиђена тим колективним уговором."

Conditions encoded: an agreement at the employer. Allowed: it is left out of the Register (entry is
optional, and possible only where the agreement provides for it). -/
def optionalEntry : Norm Agreement Bool :=
  { source := rulebookSource "čl. 2 st. 2"
    scope := fun a => a.kind = .atEmployer
    deontic := .permission fun _ registered => registered = false }

/-- The strict reading of čl. 2 st. 2: an agreement at the employer that provides no possibility of entry
is not entered. -/
def noEntryUnlessProvided : Norm Agreement Bool :=
  { source := rulebookSource "čl. 2 st. 2"
    scope := fun a => a.kind = .atEmployer ∧ a.providesForEntry = false
    deontic := .duty fun _ registered => registered = false }

/-- Witness: an agreement at the employer that says nothing about registration. -/
def witness : Agreement := { kind := .atEmployer, providesForEntry := false }

theorem collide : Collide optionalEntry mustRegister witness :=
  ⟨Norm.applies_of_no_exceptions rfl rfl, Norm.applies_of_no_exceptions rfl trivial,
    false, rfl, fun h => Bool.noConfusion h⟩

theorem collide_strict : Collide noEntryUnlessProvided mustRegister witness :=
  ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩, Norm.applies_of_no_exceptions rfl trivial,
    fun c h => by
      have h₁ : c = false := h.1
      have h₂ : c = true := h.2
      rw [h₁] at h₂
      cases h₂⟩

/-- Neither norm yields to the other and their ranks differ, so neither *lex specialis* nor *lex
posterior* reaches across, and no rule reconciles them: the collision is genuine. -/
theorem conflict : GenuineConflict optionalEntry mustRegister :=
  ⟨witness, collide, unsettled_of_rank_ne (fun h => Rank.noConfusion h) (fun h => h) (fun h => h)⟩

theorem conflict_strict : GenuineConflict noEntryUnlessProvided mustRegister :=
  ⟨witness, collide_strict, unsettled_of_rank_ne (fun h => Rank.noConfusion h) (fun h => h) (fun h => h)⟩

/-- *Lex superior* decides which norm to apply: the law over the rulebook, wherever both govern. It does
not reconcile them: the rulebook is unlawful where it collides. -/
theorem law_prevails (a : Agreement) (ha : mustRegister.applies a) (hb : optionalEntry.applies a) :
    Prevails mustRegister optionalEntry a :=
  (superior_beats_posterior (a := mustRegister) (b := optionalEntry) rfl (by decide) (fun h => h)
    (fun h => h) ha hb).2

end BihLaw.Findings.Bih0058
