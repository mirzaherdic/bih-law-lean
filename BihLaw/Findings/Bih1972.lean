import BihLaw.Defeasible

/-!
# BIH-1972 (rejected): consent of the municipality to entrusted cantonal tasks (USK čl. 14 st. 2) vs the canton's duty to transfer powers where the majorities differ (FBiH Constitution čl. V.2 st. 2)

Formalized in MH-1753. Cantonal law: Službeni glasnik Unsko-sanskog kantona 8/11, in force on 28. 5. 2011.

Why there is no conflict.
* The Constitution obliges the canton to transfer the powers ('prenijeti ovlaštenja'). It does not say in which form.
* The cantonal law knows two forms: own competences ('vlastite nadležnosti') and entrusted tasks ('povjereni poslovi'). A competence a law establishes is the
  municipality's own unless the law says that it is entrusted (čl. 12 st. 4). They differ in the supervision (čl. 79 st. 3 against 80 st. 1) and in the
  instructions (čl. 93).
* The consent is asked for one form only: 'Prije donošenja zakona kojim se **ti poslovi povjeravaju**' (čl. 14 st. 2), under the heading 'Povjeravanje poslova
  kantonalnih vlasti'.
* So where a municipality refuses, the canton keeps both by a law that makes the powers the municipality's own (`compatible`). The Constitution is read here
  as met by either form; if it asked for own competences only, the result would be the same.
* If the consent were a condition of every transfer, the two would collide (`conflict_if_every_transfer`). The article does not say so.
-/

namespace BihLaw.Findings.Bih1972

open BihLaw

/-- A municipality of the canton and a power in one of the fields of čl. V.2 st. 2 (education, culture, tourism, local business, charity, radio and television). -/
structure Case where
  /-- its majority population is not the majority in the canton as a whole -/
  majoritiesDiffer : Bool
  /-- it consents to performing the entrusted tasks -/
  consents : Bool
  deriving Repr

/-- What the canton does with the power. -/
inductive Handling where
  /-- keeps it -/
  | keeps
  /-- a law makes it the municipality's own competence (USK čl. 12 st. 1, 4) -/
  | ownCompetence
  /-- a law entrusts it as a cantonal task (USK čl. 14) -/
  | entrusted
  deriving DecidableEq, Repr

/-- Ustav FBiH čl. V.2 st. 2: "Svaki kanton može na općinu i grad na svojoj teritoriji prenijeti ovlaštenja u vezi sa obrazovanjem, kulturom, turizmom, lokalnim
poslovanjem i humanitarnom djelatnošću te radiom i televizijom, a dužan je to učiniti ako u pogledu nacionalnog sastava većinsko stanovništvo te općine,
odnosno grada nije većinsko stanovništvo u kantonu kao cjelini." -/
def mustTransfer : Norm Case Handling :=
  { source := { jurisdiction := .fbih, rank := .constitution, act := "Ustav Federacije Bosne i Hercegovine",
                gazette := "Službene novine Federacije BiH 1/94, 13/97, 16/02, 22/02, 52/02, 60/02, 18/03, 63/03, 9/04, 20/04, 33/04, 71/05, 72/05, 88/08",
                article := "čl. V.2 st. 2" }
    scope := fun c => c.majoritiesDiffer = true
    deontic := .duty fun _ h => h ≠ .keeps }

/-- USK čl. 14 st. 2: "Prije donošenja zakona kojim se ti poslovi povjeravaju nužno je pribaviti saglasnost jedinice lokalne samouprave za prihvaćanje obavljanja
tih poslova." 'Ti poslovi' are the "Poslovi kantonalnih vlasti" that st. 1 lets a law entrust. -/
def consentToEntrusting : Norm Case Handling :=
  { source := { jurisdiction := .canton "Unsko-sanski", rank := .law, act := "Zakon o lokalnoj samoupravi Unsko-sanskog kantona",
                gazette := "Službeni glasnik Unsko-sanskog kantona 8/11", article := "čl. 14 st. 2" }
    enacted := 20110528
    scope := fun _ => True
    deontic := .duty fun c h => h = .entrusted → c.consents = true }

/-- In every case one conduct honours both: the powers become the municipality's own. -/
theorem compatible (c : Case) : ¬ Collide mustTransfer consentToEntrusting c :=
  fun hc => hc.2.2 .ownCompetence ⟨fun h => Handling.noConfusion h, fun h => Handling.noConfusion h⟩

theorem not_genuine : ¬ GenuineConflict mustTransfer consentToEntrusting :=
  fun ⟨c, hc⟩ => compatible c hc.1

/-- The reading not taken: the consent is a condition of every transfer. -/
def consentToEveryTransfer : Norm Case Handling :=
  { consentToEntrusting with deontic := .duty fun c h => h ≠ .keeps → c.consents = true }

theorem conflict_if_every_transfer : GenuineConflict mustTransfer consentToEveryTransfer :=
  ⟨⟨true, false⟩,
    ⟨Norm.applies_of_no_exceptions rfl rfl, Norm.applies_of_no_exceptions rfl trivial, fun _ h => Bool.false_ne_true (h.2 h.1)⟩,
    unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) (fun h => h) (fun h => h)⟩

end BihLaw.Findings.Bih1972
