import BihLaw.Defeasible

/-!
# BIH-1919: the seal on an official act in Zapadnohercegovački kanton: must not touch the name of the signatory's function (FBiH Pravilnik o kancelarijskom poslovanju čl. 51 st. 7) vs must cover a smaller part of it (ŽZH Pravilnik o uredskom poslovanju čl. 65 st. 2)

Formalized in MH-1398. Federal rulebook: Službene novine Federacije BiH 96/19, 91/23, applied from 1. 1. 2020. Cantonal rulebook: Narodne novine Županije
Zapadnohercegovačke 1/21, in force on 14. 2. 2021. Both name the administrative bodies of the canton, its cities and municipalities (čl. 1 of each).

Modelling choices.
* Situation: a paper act a body of the canton, a city or a municipality has signed. Conduct: the one imprint of the seal on it.
* 'Naziv funkcije' and 'naziv službene dužnosti' are the same line of the act: both rulebooks print it on the right below the text, with the
  signatory's name under it (federal čl. 51 st. 6, cantonal čl. 64 st. 1 and 2).
* The federal rule is for acts that are sent out ('koji se otprema'), the cantonal one for every act.
* Exception, both sides: an act on which the facsimile was used irregularly gets no seal (federal čl. 59 st. 2, cantonal čl. 72 st. 2).
* Exception, both sides: a special regulation that decides otherwise (cantonal čl. 65 st. 2 itself; federal čl. 50 for the parts of an act).
  The federal rulebook is not such a 'poseban propis' for the canton: it is the general regulation of the same matter, office work, and the
  cantonal rulebook treats other office-work regulations as ones it replaces (čl. 108), not as ones it gives way to. On the other
  reading the pair would be settled (`settled_if_federal_rulebook_is_special`).
* Whether the Federation may prescribe the office work of cantonal bodies is the doubt of BIH-1455; it is not modelled. Cantonal čl. 108 ends the
  application of other office-work regulations in the canton; a cantonal minister cannot do that to a federal one, so it decides nothing here.
-/

namespace BihLaw.Findings.Bih1919

open BihLaw

/-- A signed paper act of an administrative body in the canton. -/
structure Act where
  /-- 'koji se otprema': it is sent out -/
  sentOut : Bool
  /-- the facsimile was put on it against the rules -/
  irregularFacsimile : Bool
  /-- a special regulation decides otherwise on the seal of such an act -/
  specialRegulation : Bool
  deriving Repr

/-- Where the imprint of the seal falls. -/
structure Imprint where
  leftOfSignature : Bool
  /-- it covers some of the text naming the signatory's function -/
  touchesFunction : Bool
  /-- it covers some of the signature -/
  touchesSignature : Bool
  /-- only the smaller part of the imprint does so ('manjim dijelom') -/
  smallerPart : Bool
  deriving Repr

def fbih (article : String) : Source :=
  { jurisdiction := .fbih, rank := .bylaw, act := "Pravilnik o kancelarijskom poslovanju u Federaciji Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 96/19, 91/23", article }

def canton (article : String) : Source :=
  { jurisdiction := .canton "Zapadnohercegovački", rank := .bylaw,
    act := "Pravilnik o sadržaju i načinu obavljanja uredskog poslovanja u Županiji Zapadnohercegovačkoj",
    gazette := "Narodne novine Županije Zapadnohercegovačke 1/21", article }

/-- Federal čl. 51 st. 7: "Na svakom službenom aktu koji se otprema stavlja se s lijeve strane potpisa ovlaštene službene osobe otisak pečata
organa iz člana 1. ovog pravilnika i to tako da otisak pečata ne zahvati tekst naziva funkcije potpisnika akta."
Exceptions: čl. 59 st. 2 ("takav akt neće ovjeriti pečatom"), čl. 50 ("Ako posebnim propisima nije drugačije određeno"). -/
def fbihSeal : Norm Act Imprint :=
  { source := fbih "čl. 51 st. 7"
    enacted := 20191228
    scope := fun a => a.sentOut = true
    exceptions := [{ source := fbih "čl. 59 st. 2", holds := fun a => a.irregularFacsimile = true },
      { source := fbih "čl. 50", holds := fun a => a.specialRegulation = true }]
    deontic := .duty fun _ c => c.leftOfSignature = true ∧ c.touchesFunction = false }

/-- Cantonal čl. 65: "(1) Na svakom aktu, s lijeve strane potpisa osobe ovlaštene za potpisivanje, stavlja se, otisak pečata obveznika vođenja
uredskog poslovanja. (2) Otisak pečata se stavlja tako da manjim dijelom zahvati naziv službene dužnosti i potpis osobe ovlaštene za
potpisivanje, ako posebnim propisima nije drukčije određeno."
Exceptions: čl. 72 st. 2 ("na takav akt neće staviti otisak pečata") and the last clause of st. 2. -/
def cantonSeal : Norm Act Imprint :=
  { source := canton "čl. 65 st. 1, 2"
    enacted := 20210214
    scope := fun _ => True
    exceptions := [{ source := canton "čl. 72 st. 2", holds := fun a => a.irregularFacsimile = true },
      { source := canton "čl. 65 st. 2", holds := fun a => a.specialRegulation = true }]
    deontic := .duty fun _ c =>
      c.leftOfSignature = true ∧ c.touchesFunction = true ∧ c.touchesSignature = true ∧ c.smallerPart = true }

/-- Every act that is sent out, outside the exceptions, is a collision. -/
theorem collide {a : Act} (ho : a.sentOut = true) (hf : a.irregularFacsimile = false) (hs : a.specialRegulation = false) :
    Collide fbihSeal cantonSeal a := by
  refine ⟨⟨ho, ?_⟩, ⟨trivial, ?_⟩, ?_⟩
  · simp [fbihSeal, hf, hs]
  · simp [cantonSeal, hf, hs]
  · intro c ⟨h1, h2⟩
    exact Bool.false_ne_true (h1.2.symm.trans h2.2.1)

/-- An ordinary signed letter that is sent out. -/
def witness : Act := { sentOut := true, irregularFacsimile := false, specialRegulation := false }

/-- The witness in words: a cantonal ministry sends a citizen a letter the minister signed by hand; no special regulation speaks of its seal.
The federal rulebook applies because the act is sent out, the cantonal one because it covers every act. The seal either touches the
word 'Ministar' or does not. The rulebooks belong to two legal orders and neither yields to the other. -/
theorem conflict : GenuineConflict fbihSeal cantonSeal :=
  ⟨witness, collide rfl rfl rfl,
    unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) (fun h => h) (fun h => h)⟩

/-- An act that stays in the body falls under the cantonal rule only. -/
theorem no_collision_if_kept {a : Act} (h : a.sentOut = false) : ¬ Collide fbihSeal cantonSeal a :=
  fun hc => Bool.false_ne_true (h.symm.trans hc.1.1)

/-- The reading not taken: the federal rulebook is itself a 'poseban propis' to which the cantonal rule yields. -/
def cantonSealYielding : Norm Act Imprint :=
  { cantonSeal with yields := fun src => src.act = (fbih "").act }

theorem settled_if_federal_rulebook_is_special : Settled fbihSeal cantonSealYielding := by
  refine ⟨⟨.express, rfl, Or.inl rfl⟩, ?_⟩
  intro β hp
  cases β with
  | specialis => exact Jurisdiction.noConfusion hp.1
  | posterior => exact Jurisdiction.noConfusion hp.1
  | superior =>
    rcases hp.1 with h | h | h
    · exact Jurisdiction.noConfusion h.1
    · exact Jurisdiction.noConfusion h.1
    · exact h
  | express =>
    rcases hp with h | h
    · exact h
    · exact h.1

end BihLaw.Findings.Bih1919
