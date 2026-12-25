import BihLaw.Defeasible

/-!
# BIH-1422, cross-check (MH-1346)

Written from the claim and the text in `corpus/` alone. Zakon o državnoj službi u Unsko-sanskom kantonu (Službeni
glasnik Unsko-sanskog kantona 14/17, 15/20, 27/25): čl. 44 st. 3 lets the head of a body promote a stručni savjetnik
(or a higher official) to a vacant post of a rukovodeći državni službenik; čl. 14 st. 3 has the head of an
administration within a body appointed by the executive authority on a public competition.

Readings, stated:

* 'Radno mjesto rukovodećeg državnog službenika' is the list of čl. 11 st. 1 tač. a, whose podtač. 3 is 'rukovodilac
  uprave i upravne organizacije koja se nalazi u sastavu organa državne službe'. Čl. 44 st. 3 leaves none of the six
  posts out, although the law does so where it wants to (čl. 32 st. 1: only podtač. 4, 5 and 6 for a takeover;
  čl. 42 st. 1: not podtač. 1, 2 and 3 for fixed-term admission). A reader could carry those limits over to čl. 44;
  its text has no such words, and the theorem rests on the text.
* Čl. 6 st. 2 allows promotion without a competition 'samo u slučajevima izričito propisanim ovim Zakonom'. It
  orders čl. 44 st. 3 before the principle of čl. 6 st. 1; it says nothing of čl. 14 st. 3 and is no priority clause
  between the two.
* 'Izuzetno od stava (1) i (2) ovog člana' departs from the limit of st. 1 and 2 to the posts of tač. b, not from
  čl. 14. So it is no `overrides`.
* The remaining conditions of st. 1 (an official of the same body, a positive grade, once in three years) are kept as
  conditions of st. 3 too: the narrower permission, so the conflict does not rest on st. 3 dropping them.
* The body is a ministry: its head (the minister) is not the 'nadležni organ izvršne vlasti', which is the Government.
  Where the head of the body is itself that authority the first half of čl. 14 st. 3 can be met, but not the second:
  a promotion is still no public competition.
-/

namespace BihLaw.Findings.Bih1422CrossCheck

open BihLaw

/-- The posts of čl. 11 st. 1. -/
inductive Post where
  /-- tač. a podtač. 1 -/
  | sekretarSPosebnimZadatkom
  /-- tač. a podtač. 2 -/
  | rukovodilacSamostalneUprave
  /-- tač. a podtač. 3: 'rukovodilac uprave i upravne organizacije koja se nalazi u sastavu organa državne službe' -/
  | rukovodilacUpraveUSastavu
  /-- tač. a podtač. 4 -/
  | sekretarOrgana
  /-- tač. a podtač. 5 -/
  | pomocnikRukovodioca
  /-- tač. a podtač. 6 -/
  | glavniKantonalniInspektor
  /-- tač. b podtač. 1 -/
  | sefOsnovneJedinice
  /-- tač. b podtač. 2 -/
  | sefUnutrasnjeJedinice
  /-- tač. b podtač. 3 -/
  | inspektor
  /-- tač. b podtač. 4 -/
  | strucniSavjetnik
  /-- tač. b podtač. 5 -/
  | visiStrucniSaradnik
  /-- tač. b podtač. 6 -/
  | strucniSaradnik
  deriving DecidableEq, Repr

/-- 'Rukovodeći državni službenici', čl. 11 st. 1 tač. a. -/
def Post.managing : Post → Bool
  | .sekretarSPosebnimZadatkom | .rukovodilacSamostalneUprave | .rukovodilacUpraveUSastavu
  | .sekretarOrgana | .pomocnikRukovodioca | .glavniKantonalniInspektor => true
  | _ => false

/-- 'na radnom mjestu stručnog savjetnika i višem radnom mjestu' (čl. 44 st. 3), in the order of čl. 11 st. 1. -/
def Post.adviserOrHigher : Post → Bool
  | .visiStrucniSaradnik | .strucniSaradnik => false
  | _ => true

/-- A post to be filled in a body, and the official considered for it. -/
structure Filling where
  /-- the body is an 'organ državne službe' of the law (čl. 1, 93) and the post is not excluded by čl. 10 -/
  governedBody : Bool
  /-- the post to be filled -/
  target : Post
  /-- 'ukoliko je pozicija rukovodećeg radnog mjesta upražnjena' -/
  vacant : Bool
  /-- the person considered is a civil servant 'iz organa kojim rukovodi' the head -/
  ownOfficial : Bool
  /-- the post that official holds -/
  current : Post
  /-- 'zasniva se na pozitivnoj ocjeni rada' (st. 1) -/
  positiveGrade : Bool
  /-- 'jednom u tri godine' (st. 1): promoted already within the last three years -/
  promotedWithinThreeYears : Bool
  deriving DecidableEq

/-- Who decides that the person takes the post. -/
inductive Decider where
  /-- 'rukovodilac organa državne službe' (here the minister) -/
  | headOfBody
  /-- 'nadležni organ izvršne vlasti' (here the Government of the canton) -/
  | executiveAuthority
  deriving DecidableEq, Repr

/-- How the post is filled. -/
structure Placement where
  decider : Decider
  /-- 'na osnovu javnog konkursa kojeg provodi posebna komisija' -/
  onCompetition : Bool
  deriving DecidableEq

def src (article : String) : Source :=
  { jurisdiction := .canton "Unsko-sanski", rank := .law
    act := "Zakon o državnoj službi u Unsko-sanskom kantonu"
    gazette := "Službeni glasnik Unsko-sanskog kantona 14/17, 15/20, 27/25"
    article := article }

/-- Čl. 44 st. 3: the head's own judgement of the official. -/
def capable : OpenTerm Filling :=
  { term := "ukoliko ocijeni da je državni službenik stečenim iskustvom, vještinama i znanjem pokazao da bi odgovorno i stručno obavljao poslove tog radnog mjesta"
    source := src "čl. 44 st. 3"
    decidedBy := "rukovodilac organa državne službe; on appeal the Odbor za žalbe (čl. 28 st. 4)"
    why := "an assessment of experience, skills and knowledge for which the law gives no measure" }

/-- Čl. 44 st. 3: 'Izuzetno od stava (1) i (2) ovog člana, unapređenje na radno mjesto rukovodećeg državnog službenika
rukovodilac organa državne službe može izvršiti ukoliko ocijeni da je državni službenik stečenim iskustvom, vještinama
i znanjem pokazao da bi odgovorno i stručno obavljao poslove tog radnog mjesta. Unapređenje se u tom slučaju može
izvršiti samo ako se državni službenik u organu državne službe nalazi na radnom mjestu stručnog savjetnika i višem
radnom mjestu, te ukoliko je pozicija rukovodećeg radnog mjesta upražnjena.' St. 4: 'Rješenje o unapređenju donosi
rukovodilac organa državne službe.' From st. 1: 'jednom u tri godine', 'državnog službenika iz organa kojim rukovodi',
'zasniva se na pozitivnoj ocjeni rada'. In force 16. 8. 2017. -/
def promotion : Norm Filling Placement :=
  { source := src "čl. 44 st. 3"
    enacted := 20170816
    scope := fun s => s.governedBody = true ∧ s.target.managing = true ∧ s.vacant = true ∧ s.ownOfficial = true ∧
      s.current.adviserOrHigher = true ∧ s.positiveGrade = true ∧ s.promotedWithinThreeYears = false ∧
      capable.Holds s
    deontic := .permission fun _ c => c.decider = .headOfBody ∧ c.onCompetition = false }

/-- Čl. 14 st. 3: 'Rukovodioca uprave i upravne organizacije u sastavu organa državne službe imenuje nadležni organ
izvršne vlasti na osnovu javnog konkursa kojeg provodi posebna komisija u skladu sa propisom organa u kojem se vrši
imenovanje.' Its one condition is the post; it writes no exception. -/
def appointment : Norm Filling Placement :=
  { source := src "čl. 14 st. 3"
    enacted := 20170816
    scope := fun s => s.governedBody = true ∧ s.vacant = true ∧ s.target = .rukovodilacUpraveUSastavu
    deontic := .duty fun _ c => c.decider = .executiveAuthority ∧ c.onCompetition = true }

/-- The post of head of an administration within a ministry is vacant; a stručni savjetnik of the ministry with a
positive grade, not promoted in the last three years, is considered for it. -/
def witness : Filling :=
  { governedBody := true, target := .rukovodilacUpraveUSastavu, vacant := true, ownOfficial := true
    current := .strucniSavjetnik, positiveGrade := true, promotedWithinThreeYears := false }

/-- The same official and the vacant post of the ministry's secretary: only čl. 44 st. 3 speaks. -/
def secretaryPost : Filling := { witness with target := .sekretarOrgana }

/-- The same post with a stručni saradnik considered: only čl. 14 st. 3 speaks. -/
def juniorOfficial : Filling := { witness with current := .strucniSaradnik }

/-- In every filling both articles govern, what čl. 44 st. 3 allows breaks čl. 14 st. 3. -/
theorem collide {s : Filling} (ha : promotion.scope s) (hb : appointment.scope s) :
    Collide promotion appointment s :=
  ⟨Norm.applies_of_no_exceptions rfl ha, Norm.applies_of_no_exceptions rfl hb,
    ⟨.headOfBody, false⟩, ⟨rfl, rfl⟩, fun h => Bool.noConfusion h.2⟩

/-- Neither article is the special one: čl. 44 st. 3 reaches the other managing posts, čl. 14 st. 3 every candidate.
The first half needs that the head may judge an official fit for a secretary's post too (`h`). -/
theorem unsettled (h : capable.Holds secretaryPost) :
    ¬ Settled promotion appointment ∧ ¬ Settled appointment promotion :=
  unsettled_within_act_of_incomparable rfl
    (not_moreSpecific_of (t := secretaryPost) ⟨rfl, rfl, rfl, rfl, rfl, rfl, rfl, h⟩
      (fun hb => Post.noConfusion hb.2.2))
    (not_moreSpecific_of (t := juniorOfficial) ⟨rfl, rfl, rfl⟩
      (fun ha => Bool.noConfusion ha.2.2.2.2.1))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- **Witness** `witness`: the post is one of čl. 11 st. 1 tač. a, vacant, and the official is a stručni savjetnik of
the ministry, so if the minister judges the official fit (open term) čl. 44 st. 3 allows a promotion by the minister's
decision without a competition; the post is also the one čl. 14 st. 3 has the Government fill on a public competition. -/
theorem conflict (h : Determined [capable] witness) (h' : Determined [capable] secretaryPost) :
    GenuineConflict promotion appointment :=
  ⟨witness, collide ⟨rfl, rfl, rfl, rfl, rfl, rfl, rfl, h _ (by simp)⟩ ⟨rfl, rfl, rfl⟩,
    unsettled (h' _ (by simp))⟩

/-- Čl. 44 st. 3 read with the limit čl. 32 st. 1 writes for takeovers (podtač. 4, 5 and 6 only), which its own text
does not have. -/
def promotionLimited : Norm Filling Placement :=
  { promotion with
    scope := fun s => promotion.scope s ∧
      (s.target = .sekretarOrgana ∨ s.target = .pomocnikRukovodioca ∨ s.target = .glavniKantonalniInspektor) }

/-- Control: on that reading the two never meet. The finding rests on čl. 44 st. 3 naming every managing post. -/
theorem no_conflict_if_limited : ¬ GenuineConflict promotionLimited appointment := by
  intro ⟨s, ⟨ha, hb, _⟩, _⟩
  have h1 := ha.1.2
  have h2 : s.target = .rukovodilacUpraveUSastavu := hb.1.2.2
  rw [h2] at h1
  rcases h1 with h | h | h <;> cases h

end BihLaw.Findings.Bih1422CrossCheck
