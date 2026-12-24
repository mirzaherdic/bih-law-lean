import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-1073: who sets the school's own part of the curriculum for a vocational subject: the teachers' council (state Okvirni zakon o srednjem stručnom obrazovanju i obuci čl. 9 st. 3) vs the governing board (SBK Zakon o srednjoj školi čl. 25 st. 2)

Formalized in MH-920.

Okvirni zakon o srednjem stručnom obrazovanju i obuci u Bosni i Hercegovini (VET; Službeni glasnik BiH 63/08):
* čl. 8 st. 1: curricula 'sastoje se od zajedničkog jezgra …, planova i programa za stručne predmete i dijela nastavnog plana i
  programa koji se osmišljava u školama'. st. 2: 'Nastavni plan i program … donosi nadležni ministar.'
* čl. 9 st. 2: 'Dio nastavnog plana i programa koji se izrađuje u školama ne sadrži više od 30% …'
* čl. 9 st. 3: 'Dio nastavnog plana i programa za svaki stručni predmet, na prijedlog stručnog aktiva, utvrđuje nastavničko vijeće
  škole, a odobrava nadležni ministar.'
* čl. 2 tač. b: the schools governed (technical, vocational, art …). čl. 24: the cantons' laws 'bit će usaglašeni'.

Zakon o srednjoj školi (SS; Službene novine Srednjobosanskog kantona 11/01, 17/04; the amending law 15/12 is not in corpus):
* čl. 25 st. 1: 'Sastavni dio nastavnog plana i programa … za svaku vrstu škole, grupu nastavnih predmeta, odnosno predmet čine i
  specifični sadržaji čiji obim ne može biti veći od 20% …'
* čl. 25 st. 2: 'Specifične sadržaje … utvrđuje upravni odbor srednje škole, na osnovu prijedloga osnivača, učenika, njihovih
  roditelja, odnosno staratelja i nastavničkog vijeća škole, uz prethodno pribavljeno mišljenje Ministarstva.'

**The reading that decides it** (`Reading`): are the 'specifični sadržaji' the part of VET čl. 9 st. 3?
* `.samePart` (taken). VET čl. 8 st. 1 lists all the parts a curriculum consists of. Contents an organ of the school sets are neither
  the common core nor the minister's programme for the vocational subjects; what is left is the part designed in the schools. SS čl. 25
  st. 1 calls them a component of the curriculum itself, for a single subject too, and caps them by share, as VET čl. 9 st. 2 does. And
  VET čl. 9 st. 3, read with st. 2 and čl. 8 st. 2, is about that part: the rest is the minister's.
* `.additional`: they are something beside that part. Then each organ sets its own and nothing collides (`no_collision_additional`).

Modelling choices.
* Situation: a school's specific contents for one subject are set: whether the school is one of VET čl. 2 tač. b, whether the subject
  is vocational. Conduct: the organ that sets them ('utvrđuje', the same verb in both acts). One part is set by one organ: SS gives the
  council a proposal only, and VET gives the board nothing here (čl. 16 st. 1 lists its tasks without the curriculum).
* The shares (30% in VET čl. 9 st. 2, 20% or 40% in SS čl. 25 st. 1 and 3) limit the contents, not who sets them: the situation is
  contents within both. Ordinary contents stay under 20%.
* SS čl. 37 st. 2: for an experimental school 'može se donijeti odluka o odstupanju od odredaba ovoga zakona u primjeni … nastavnog
  plana i programa': an exception to the cantonal norm (`experimental`, added after the cross-check, MH-1221).
* The minister's approval (VET) against the Ministry's opinion (SS) is not relied on: the Ministry can give both.
* Priority: two legal orders, no deferring clause. Whether the State could bind the cantons in secondary education is a
  constitutional question this module does not decide, as in BIH-0559.
-/

namespace BihLaw.Findings.Bih1073

/-- The specific contents of one subject, to be set in a secondary school of Srednjobosanski kanton. -/
structure Contents where
  /-- the school is one of VET čl. 2 tač. b -/
  vetSchool : Bool
  /-- 'stručni predmet' -/
  vocationalSubject : Bool
  /-- a decision for an experimental school departs from SS on the curriculum (SS čl. 37 st. 2) -/
  experimentalDeparture : Bool
  deriving Repr

/-- The organ that sets them. -/
inductive Organ where
  /-- nastavničko vijeće -/
  | teachersCouncil
  /-- upravni odbor -/
  | governingBoard
  deriving Repr, DecidableEq

/-- Two readings of 'specifični sadržaji' (SS čl. 25) beside the part of VET čl. 9 st. 3. -/
inductive Reading where
  | samePart
  | additional
  deriving Repr, DecidableEq

/-- VET čl. 9 st. 3 (quoted above). Conditions encoded: a school of čl. 2 tač. b, a vocational subject, and that the contents are the
school's part of the curriculum (the reading). Compliant: the teachers' council sets them. -/
def framework (r : Reading) : Norm Contents Organ :=
  { source :=
      { jurisdiction := .state, rank := .law,
        act := "Okvirni zakon o srednjem stručnom obrazovanju i obuci u Bosni i Hercegovini",
        gazette := "Službeni glasnik BiH 63/08", article := "čl. 9 st. 3" }
    scope := fun s => r = .samePart ∧ s.vetSchool = true ∧ s.vocationalSubject = true
    deontic := .duty fun _ o => o = .teachersCouncil }

/-- SS čl. 37 st. 2 (quoted above): a decision for an experimental school may depart from the law. -/
def experimental : Exception Contents :=
  { source :=
      { jurisdiction := .canton "Srednjobosanski", rank := .law, act := "Zakon o srednjoj školi",
        gazette := "Službene novine Srednjobosanskog kantona 11/01, 17/04", article := "čl. 37 st. 2" }
    holds := fun s => s.experimentalDeparture = true }

/-- SS čl. 25 st. 2 (quoted above). It has no condition beyond the situation: every secondary school, every subject. Compliant: the
governing board sets them. -/
def canton : Norm Contents Organ :=
  { source :=
      { jurisdiction := .canton "Srednjobosanski", rank := .law, act := "Zakon o srednjoj školi",
        gazette := "Službene novine Srednjobosanskog kantona 11/01, 17/04", article := "čl. 25 st. 2" }
    scope := fun _ => True
    exceptions := [experimental]
    deontic := .duty fun _ o => o = .governingBoard }

/-- A technical school in Vitez sets the specific contents of a vocational subject for 2027/28. -/
def witness : Contents := { vetSchool := true, vocationalSubject := true, experimentalDeparture := false }

/-- If the board sets them, VET čl. 9 st. 3 is broken; if the teachers' council does, SS čl. 25 st. 2 is. Different legal orders and
no deferring clause: genuine. -/
theorem conflict : GenuineConflict (framework .samePart) canton :=
  ⟨witness,
    ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl⟩,
      ⟨trivial, fun e he h => by
        have he' : e = experimental := List.mem_singleton.1 he
        subst he'
        exact Bool.noConfusion (show false = true from h)⟩,
      fun _ ⟨h1, h2⟩ => Organ.noConfusion (h1.symm.trans h2)⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- On the reading not taken nothing collides anywhere. -/
theorem no_collision_additional (s : Contents) : ¬ Collide (framework .additional) canton s :=
  fun ⟨⟨h, _⟩, _⟩ => Reading.noConfusion h.1

/-- Control: an experimental school for which a decision departs from the cantonal law. -/
theorem no_collision_experimental (r : Reading) (s : Contents) (h : s.experimentalDeparture = true) :
    ¬ Collide (framework r) canton s :=
  not_collide_of_defeated_right ⟨experimental, List.mem_singleton.2 rfl, h⟩

/-- Control: a gymnasium. -/
theorem no_collision_outside_vet (r : Reading) (s : Contents) (h : s.vetSchool = false) : ¬ Collide (framework r) canton s :=
  fun ⟨⟨hs, _⟩, _⟩ => Bool.noConfusion (h.symm.trans hs.2.1)

/-- Control: a general subject. -/
theorem no_collision_general_subject (r : Reading) (s : Contents) (h : s.vocationalSubject = false) :
    ¬ Collide (framework r) canton s :=
  fun ⟨⟨hs, _⟩, _⟩ => Bool.noConfusion (h.symm.trans hs.2.2)

end BihLaw.Findings.Bih1073
