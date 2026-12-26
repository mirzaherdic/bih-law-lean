import BihLaw.Defeasible

/-!
# BIH-3280: appointment of the secretary of a municipal council in Kanton 10: by the council (Zakon o lokalnoj samoupravi čl. 17 st. 2) vs by the mayor (Ustav Hercegbosanske županije čl. 69 tač. a)

Formalized in MH-2266. Rejected: the secretary of the council is not one of the 'općinski dužnosnici' of čl. 69 (`not_genuine`), the reading taken for
the federal clause in BIH-2277 ('općinski službenici', Ustav Federacije BiH čl. VI.6 tač. a).

**Does 'dužnosnici' differ from 'službenici'?** The Constitution does not define the word. It is wider in ordinary use (the holder of a 'dužnost'), but here
it is read as the officials of the administration the mayor leads, because:
* čl. 69 is the canton's version of čl. VI.6 of the federal Constitution: the same mayor, 'imenovanje i smjenjivanje općinskih dužnosnika' for
  'imenovanje i smjenjivanje općinskih službenika' (tač. a), and the same persons in the cooperation with the ombudsmen (tač. c of both);
* the widest reading, every holder of a municipal office, is not the Constitution's: it would give the mayor the president of the council too, whose
  election čl. 62 st. 1 b) leaves to the council (`widest_reading_takes_the_chair`). So the word must be limited to the mayor's own side;
* the only other place with the word, čl. 26 st. 1 i), has the Assembly elect its president, a deputy 'te ostalih dužnosnika sukladno zakonu': a representative
  body elects its own officers as a law provides. Čl. 17 st. 2 of the law does the same for the council, which adopts its own rules of procedure (čl. 62 st. 1 e);
* the cantonal law gives the mayor 'imenovanje i smjenjivanje općinskih službenika' (čl. 23 st. 2 item 5) beside the municipal services the mayor leads, and
  has the council elect its secretary next to its president (čl. 17 st. 1, 2).

Against it: čl. 26 st. 1 i) also shows that a 'dužnosnik' can be someone a representative body elects, and the law calls the secretary's work a 'dužnost', so the
word fits the secretary more easily than 'službenik' does; čl. 62 does not name the secretary among the council's tasks. On the reading that takes in the
secretary but not the president, the conflict would stand (`conflict_if_official`).

The mayor's responsibility is read as exclusive, as in BIH-2277: a post is filled by one act of one organ. The rejection does not rest on this point.
-/

namespace BihLaw.Findings.Bih3280

open BihLaw

/-- A post in a municipality of the canton that is to be filled. -/
inductive Post where
  | councilPresident
  | councilSecretary
  | administration
  deriving Repr, DecidableEq

/-- The organ that fills it. -/
inductive Organ where
  | council
  | mayor
  deriving Repr, DecidableEq

def constitutionSource (article : String) : Source :=
  { jurisdiction := .canton "10", rank := .constitution, act := "Ustav Hercegbosanske županije"
    gazette := "Narodne novine Hercegbosanske županije 3/96 (pročišćen tekst; first published in 1/96), 9/00, 9/04, 10/05; Službene novine Federacije BiH 24/98 (presuda Ustavnog suda FBiH U-11/97)"
    article }

/-- Čl. 69 st. 1 a): "Općinski načelnik odgovoran je za: a) imenovanje i smjenjivanje općinskih dužnosnika". `official` says which posts are those of
'općinski dužnosnici'. `enacted` is not given; nothing here depends on it. -/
def constitution (official : Post → Prop) : Norm Post Organ :=
  { source := constitutionSource "čl. 69 tač. a"
    scope := official
    deontic := .duty fun _ o => o = .mayor }

/-- Čl. 62 st. 1 b): "Općinsko vijeće odgovorno je za: … b) organiziranje izbora za predsjednika općinskog vijeća". Read as an election in the council. -/
def presidentElection : Norm Post Organ :=
  { source := constitutionSource "čl. 62 tač. b"
    scope := fun p => p = .councilPresident
    deontic := .duty fun _ o => o = .council }

/-- Cantonal law čl. 17 st. 2: "Općinsko vijeće bira, na prijedlog izabranih općinskih vijećnika, tajnika općinskog vijeća koji tu dužnost obavija
profesionalno" ('obavija' as printed). `enacted` is not given; nothing here depends on it. -/
def cantonLaw : Norm Post Organ :=
  { source := { jurisdiction := .canton "10", rank := .law, act := "Zakon o lokalnoj samoupravi"
                gazette := "Narodne novine Hercegbosanske županije 4/98, 13/00, 10/05", article := "čl. 17 st. 2" }
    scope := fun p => p = .councilSecretary
    deontic := .duty fun _ o => o = .council }

/-- The reading taken: the 'općinski dužnosnici' are the officials of the administration the mayor leads. -/
def officialOfAdministration (p : Post) : Prop := p = .administration

/-- A wider reading, not taken: everyone in a municipal post but the president of the council. -/
def officialButPresident (p : Post) : Prop := p ≠ .councilPresident

/-- The widest reading: every holder of a municipal office. -/
def anyOfficial (_ : Post) : Prop := True

/-- On the reading taken no post falls under both norms. -/
theorem no_common_post (p : Post) :
    ¬ ((constitution officialOfAdministration).applies p ∧ cantonLaw.applies p) :=
  fun h => Post.noConfusion (h.1.1.symm.trans h.2.1)

/-- So the two norms do not conflict. -/
theorem not_genuine : ¬ GenuineConflict cantonLaw (constitution officialOfAdministration) :=
  fun ⟨p, hc, _⟩ => no_common_post p ⟨hc.2.1, hc.1⟩

/-- The widest reading sets čl. 69 against čl. 62 of the same Constitution: the president of the council would be the mayor's to appoint. -/
theorem widest_reading_takes_the_chair : Collide presidentElection (constitution anyOfficial) .councilPresident :=
  ⟨Norm.applies_of_no_exceptions rfl rfl, Norm.applies_of_no_exceptions rfl trivial,
    fun _ ho => Organ.noConfusion (ho.1.symm.trans ho.2)⟩

/-- If the secretary were one of the 'općinski dužnosnici', the conflict would stand: the law is of lower rank, and nothing settles the pair. -/
theorem conflict_if_official : GenuineConflict cantonLaw (constitution officialButPresident) :=
  ⟨.councilSecretary,
    ⟨Norm.applies_of_no_exceptions rfl rfl, Norm.applies_of_no_exceptions rfl (fun h => Post.noConfusion h),
      fun _ ho => Organ.noConfusion (ho.1.symm.trans ho.2)⟩,
    unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)⟩

end BihLaw.Findings.Bih3280
