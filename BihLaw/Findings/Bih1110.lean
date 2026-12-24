import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-1110: pupils of vocational and art schools in Hercegovačko-neretvanski kanton with excellent success throughout are exempt from the final exam (Zakon o srednjoškolskom odgoju i obrazovanju čl. 82 st. 2) vs secondary vocational education and training ends by taking the final exam/matura (state Okvirni zakon o srednjem stručnom obrazovanju i obuci čl. 11 st. 2)

Formalized in MH-927; the shape of the certified BIH-0559 (Posavski), without its final paper.

Okvirni zakon o srednjem stručnom obrazovanju i obuci u Bosni i Hercegovini (Službeni glasnik BiH 63/08), čl. 11: '(2)
Srednje stručno obrazovanje i obuka završavaju se polaganjem završnog ispita/mature. (3) Pravila i procedure ocjenjivanja i
ispitivanja određuju nadležne obrazovne vlasti u skladu sa standardima dostignuća učenika …'. čl. 2 tač. b: the
institutions are secondary schools organised 'kao srednja tehnička i stručna škola, umjetnička škola, škole posebne namjene i
druge vrste škola …'. čl. 24: the cantons' laws 'bit će usaglašeni sa odredbama ovog zakona, najkasnije u roku od 6 mjeseci'.

Zakon o srednjoškolskom odgoju i obrazovanju (Službene novine Hercegovačko-neretvanskog kantona 8/00, 4/04, 5/04, 8/06). **The
text is not from the gazette**: it is the unofficial consolidation of the canton's Ministry of Education. čl. 82 st. 1: 'Na
kraju srednjoškolskog obrazovanja učenik polaže maturu ili završni ispit. Maturu polaže učenik gimnazije, a završni ispit
polaže učenik stručne i srednje umjetničke škole.' st. 2: 'Učenici koji su tokom cjelokupnog srednjoškolskog obrazovanja
imali uspjeh odličan (5) oslobođeni su polaganja mature, odnosno završnog ispita.' The exemption is the same in the Zavod's
consolidation and in the Ministry's copy of 8/00 as adopted. čl. 14 st. 4: 'Stručne škole jesu: tehničke, industrijske,
zanatske i druge …'.

Modelling choices.
* Situation: a pupil finishing a secondary school of the canton, by kind of school (čl. 12 st. 1) and success. The other kinds
  of school are not modelled.
* Conduct: how the education is completed, by the final exam (or matura) or exempted from it.
* Čl. 82 st. 2 is a permission; it is the cantonal act's own exception to st. 1, so nothing collides inside the act.
* 'završavaju se polaganjem' is read as a requirement, as in BIH-0559 and its cross-check. 63/08 čl. 11 st. 3 is not an
  exception: rules on how pupils are examined are not a power to dispense with the exam st. 2 names.
* Binding force: 63/08 čl. 24. Whether the State may bind the cantons in education is not decided. No clause of either act
  yields to the other on this point (`unsettled_of_order_ne`). No law of the canton on vocational education is in `corpus/`;
  such a law settled the ŽZH twin (BIH-0786).
-/

namespace BihLaw.Findings.Bih1110

/-- Kinds of secondary school (cantonal čl. 12 st. 1 items 1 to 3). -/
inductive SchoolKind where
  | gymnasium
  /-- 'stručne škole': technical, industrial, crafts and others (čl. 14 st. 4) -/
  | vocational
  | art
  deriving Repr, DecidableEq

/-- Schools of 63/08 čl. 2 tač. b: 'srednja tehnička i stručna škola, umjetnička škola'. -/
def SchoolKind.isVet : SchoolKind → Bool
  | .gymnasium => false
  | .vocational => true
  | .art => true

/-- A pupil at the end of secondary education in the canton. -/
structure Pupil where
  school : SchoolKind
  /-- 'tokom cjelokupnog srednjoškolskog obrazovanja imali uspjeh odličan (5)' -/
  excellentThroughout : Bool
  deriving Repr

/-- How the pupil completes secondary education. -/
inductive Completion where
  /-- by taking the final exam, or in a gymnasium the matura -/
  | byExam
  /-- without it, exempted under čl. 82 st. 2 -/
  | exempted
  deriving Repr, DecidableEq

/-- 63/08 čl. 11 st. 2: 'Srednje stručno obrazovanje i obuka završavaju se polaganjem završnog ispita/mature.'

Condition encoded: a pupil of an institution of čl. 2 tač. b. Compliant: the education is completed by taking the exam. -/
def framework : Norm Pupil Completion :=
  { source :=
      { jurisdiction := .state, rank := .law,
        act := "Okvirni zakon o srednjem stručnom obrazovanju i obuci u Bosni i Hercegovini",
        gazette := "Službeni glasnik BiH 63/08",
        article := "čl. 11 st. 2" }
    scope := fun p => p.school.isVet = true
    deontic := .duty fun _ c => c = .byExam }

/-- Čl. 82 st. 2: 'Učenici koji su tokom cjelokupnog srednjoškolskog obrazovanja imali uspjeh odličan (5) oslobođeni su
polaganja mature, odnosno završnog ispita.'

Condition encoded: excellent success throughout, in any kind of school ('mature, odnosno završnog ispita'). Allowed:
completion without the exam. -/
def exemption : Norm Pupil Completion :=
  { source :=
      { jurisdiction := .canton "Hercegovačko-neretvanski", rank := .law,
        act := "Zakon o srednjoškolskom odgoju i obrazovanju",
        gazette := "Službene novine Hercegovačko-neretvanskog kantona 8/00, 4/04, 5/04, 8/06",
        article := "čl. 82 st. 2" }
    scope := fun p => p.excellentThroughout = true
    deontic := .permission fun _ c => c = .exempted }

/-- The norms collide for every excellent pupil of a vocational or art school. -/
theorem collide (p : Pupil) (hs : p.school.isVet = true) (he : p.excellentThroughout = true) :
    Collide framework exemption p :=
  ⟨Norm.applies_of_no_exceptions rfl hs, Norm.applies_of_no_exceptions rfl he,
    ⟨.exempted, rfl, fun h => Completion.noConfusion h⟩⟩

/-- Witness: a pupil of a four-year technical school in Mostar with excellent success in all four grades finishes in June
2027. The school is a 'stručna škola' (cantonal čl. 14 st. 4) and an institution of 63/08 čl. 2 tač. b, so the framework law
has the education end by the final exam; čl. 82 st. 2 exempts the pupil from it. Two legal orders, no deferring clause:
genuine. -/
theorem conflict : GenuineConflict framework exemption :=
  ⟨⟨.vocational, true⟩, collide _ rfl rfl, unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- The same for a pupil of an art school. -/
theorem conflict_art : GenuineConflict framework exemption :=
  ⟨⟨.art, true⟩, collide _ rfl rfl, unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- Control: a gymnasium pupil is outside the vocational framework law. -/
theorem no_collision_gymnasium (e : Bool) : ¬ Collide framework exemption ⟨.gymnasium, e⟩ :=
  fun h => Bool.noConfusion h.1.1

/-- Control: a pupil without excellent success throughout is not exempted. -/
theorem no_collision_not_excellent (k : SchoolKind) : ¬ Collide framework exemption ⟨k, false⟩ :=
  fun h => Bool.noConfusion h.2.1.1

end BihLaw.Findings.Bih1110
