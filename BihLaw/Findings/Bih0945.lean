import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0945: a building begun before the 2022 orthophoto images but not on the satellite image of the Canton: legalisation may be granted (TK Zakon o uvjetima i postupku legalizacije bespravno izgrađenih građevina čl. 3 st. 1), and the spatial planning law applies to it instead (čl. 5 st. 5)

Tuzlanski kanton: Zakon o uvjetima i postupku legalizacije bespravno izgrađenih građevina (LEG; Službene novine Tuzlanskog
kantona 3/26, official consolidated text). Formalized in MH-902.

* LEG čl. 3 st. 1: "Legalizacija bespravno izgrađene građevine može se vršiti za građevinu koja je, do dana izrade ortofoto
  snimaka Federacije BiH iz 2022. godine, započeta, izgrađena, dograđena …, rekonstruisana ili sanirana bez odobrenja za
  građenje, kao i građevinu za koju postoji odobrenje za građenje, ali je investitor odstupio od uvjeta …"
* LEG čl. 5 st. 5: "Za bespravno izgrađenu građevinu za koju nije blagovremeno podnesen zahtjev …, ili je zahtjev odbačen odnosno
  odbijen, kao i u slučajevima gdje se bespravna građevina ne nalazi na satelitskom snimku područja Kantona, primjenjivat će se
  odredbe Zakona o prostornom uređenju i građenju."

**Two images.** The amending laws, read in the canton's gazette in MH-902 (record: the act's `meta.json`), show which image is meant:
* 5/08 made the day of the *satellite* image the cut-off of čl. 3 st. 1 and dated it, "најкасније до 19. 07. 2007. године";
* 10/11 added the words on the satellite image to čl. 5 st. 5, in step with that cut-off;
* 11/18 put the *orthophoto* images of 2018 in place of the satellite image in čl. 3 st. 1, čl. 5a st. 3 (now 6 st. 3) and čl. 22 st. 2
  (now 24 st. 2), and left čl. 5 st. 5 as it was;
* 17/23 replaced 2018 by 2022 in the same three places, and again not in čl. 5 st. 5.

So the image of čl. 5 st. 5 is not the orthophoto of čl. 3 st. 1, and what is built between the two images falls under both provisions.
The norms below take the words of the text in force only: whether the building is on the satellite image is a fact of the
situation (`onSatelliteImage`), whatever that image's day.

**Conduct** is what the authority does with a request: legalises the building, or leaves it to the spatial planning law. That law
has no legalisation of its own and orders the removal of what was built without a permit (Zakon o prostornom uređenju i građenju
čl. 156 st. 1), so an authority cannot do both.

**The other conditions** stand as exceptions to čl. 3 st. 1, each with its article: the excluded places (čl. 3 st. 2, 5, 6), the late
request (čl. 5 st. 4) and the refusal where čl. 8 (or 9) is not met (čl. 16). Two of those conditions are open terms.

**Priority.** One act, so *lex posterior* does not order the two; neither scope contains the other (an old house is on the
image and under čl. 3 only; a house begun in 2023 is on neither image and under čl. 5 st. 5 only); no clause names the other.

**Readings not taken.** (1) Čl. 5 st. 5 as an exception to čl. 3 st. 1: nothing would collide (`apart_if_exception`), but then no building
begun after the satellite image could be legalised, and the cut-offs of 11/18 and 17/23 would have moved nothing
(`later_cutoff_idle_if_exception`). (2) 'Satelitski snimak' as another name for the orthophoto images: nothing would collide
(`apart_if_same_image`), but 11/18 replaced the one by the other as different things. (3) The provisions ordered by the amending
laws that wrote them: the later cut-off would prevail (`settled_if_ordered_by_amendments`). The method does not order provisions
of one consolidated act so, and the consolidation of 2026 kept both; it is what an authority may well do.
-/

namespace BihLaw.Findings.Bih0945

open BihLaw

/-- A building in the Canton for which the authority has to say whether it can be legalised. -/
structure Building where
  /-- built, begun or altered without a building permit or against its conditions (LEG čl. 2) -/
  unlawful : Bool
  /-- the day the building was begun, `YYYYMMDD` -/
  begun : Nat
  /-- it is on the satellite image of the Canton (čl. 5 st. 5) -/
  onSatelliteImage : Bool
  /-- the request was filed by 31 December 2026 (čl. 5 st. 1) -/
  requestInTime : Bool
  /-- it stands in a place where čl. 3 st. 2, 5 or 6 excludes legalisation, and none of the releases of st. 2–6 helps -/
  excludedPlace : Bool
  /-- it fits the planning documents (čl. 8 tač. b) or, where čl. 9 applies, the buildings around it -/
  fitsPlan : Bool
  /-- it meets the building standards, or was built by 1 June 1974 and is exempt from them (čl. 8 tač. d) -/
  meetsStandards : Bool
  deriving Repr

/-- What the authority does with the request. -/
inductive Handling where
  | legalise
  /-- leaves the building to the spatial planning law, which has no legalisation -/
  | applyPlanningLaw
  deriving DecidableEq, Repr

def legSrc (article : String) : Source :=
  { jurisdiction := .canton "Tuzlanski", rank := .law,
    act := "Zakon o uvjetima i postupku legalizacije bespravno izgrađenih građevina",
    gazette := "Službene novine Tuzlanskog kantona 3/26 – prečišćeni tekst", article }

/-- LEG čl. 8 tač. a. -/
def publicInterest : OpenTerm Building :=
  { term := "ne ugrožava opći javni interes"
    source := legSrc "čl. 8 tač. a"
    decidedBy := "the Ministry or the municipal/city authority deciding on the request (čl. 4), under appeal and court review"
    why := "the law gives no criteria for the general public interest" }

/-- LEG čl. 8 tač. c. -/
def environment : OpenTerm Building :=
  { term := "ne utječe negativno na uvjete zaštite okoliša, terena (klizišta), stanovništva i materijalnih dobara"
    source := legSrc "čl. 8 tač. c"
    decidedBy := "the Ministry or the municipal/city authority deciding on the request (čl. 4), under appeal and court review"
    why := "whether an effect is negative is an assessment the law does not define" }

/-- The conditions of čl. 8 (with čl. 9). -/
def meetsArticle8 (b : Building) : Prop :=
  publicInterest.Holds b ∧ b.fitsPlan = true ∧ environment.Holds b ∧ b.meetsStandards = true

/-- LEG čl. 3 st. 1 (quoted above), `ortho` being the day in 2022 on which the orthophoto images were made. Conditions encoded: an
unlawfully built building, begun by that day. Exceptions: čl. 3 st. 2 ("Neće se legalizirati …", with st. 5 and 6), čl. 5 st. 4
("Zahtjev podnesen nakon isteka roka … odbacit će se kao neblagovremen") and čl. 16 (refusal "ukoliko nisu ispunjeni uvjeti
predviđeni člancima 8. i 9."). Allowed: legalising it. -/
def mayLegalise (ortho : Nat) : Norm Building Handling :=
  { source := legSrc "čl. 3 st. 1",
    scope := fun b => b.unlawful = true ∧ b.begun ≤ ortho,
    exceptions :=
      [{ source := legSrc "čl. 3 st. 2", holds := fun b => b.excludedPlace = true },
       { source := legSrc "čl. 5 st. 4", holds := fun b => b.requestInTime = false },
       { source := legSrc "čl. 16", holds := fun b => ¬ meetsArticle8 b }],
    deontic := .permission fun _ h => h = .legalise }

/-- LEG čl. 5 st. 5, the case of the image (quoted above). Conditions encoded: an unlawfully built building that is not on the
satellite image of the Canton. Compliant: the spatial planning law is applied. The provision's other cases (no request in time,
a request rejected or refused) are not modelled: they follow a decision and do not meet čl. 3 st. 1. -/
def planningLawApplies : Norm Building Handling :=
  { source := legSrc "čl. 5 st. 5",
    scope := fun b => b.unlawful = true ∧ b.onSatelliteImage = false,
    deontic := .duty fun _ h => h = .applyPlanningLaw }

/-- A family house begun without a permit in June 2015, so not on the satellite image of 2007; request in time. -/
def house : Building :=
  { unlawful := true, begun := 20150601, onSatelliteImage := false, requestInTime := true, excludedPlace := false,
    fitsPlan := true, meetsStandards := true }

/-- A house begun in 1990: under čl. 3 st. 1, not under the image clause. -/
def oldHouse : Building := { house with begun := 19900601, onSatelliteImage := true }

/-- A house begun in 2023: under the image clause, not under čl. 3 st. 1. -/
def newHouse : Building := { house with begun := 20230601 }

theorem mayLegalise_applies (ortho : Nat) (b : Building) (hu : b.unlawful = true) (hb : b.begun ≤ ortho)
    (hp : b.excludedPlace = false) (hr : b.requestInTime = true) (h8 : meetsArticle8 b) : (mayLegalise ortho).applies b := by
  refine ⟨⟨hu, hb⟩, ?_⟩
  intro e he
  simp only [mayLegalise, List.mem_cons, List.not_mem_nil, or_false] at he
  rcases he with rfl | rfl | rfl
  · intro h; exact Bool.noConfusion (hp.symm.trans h)
  · intro h; exact Bool.noConfusion (hr.symm.trans h)
  · intro h; exact h h8

/-- The collision, on every building between the two images that meets the other conditions. -/
theorem collide_of (ortho : Nat) (b : Building) (hu : b.unlawful = true) (hb : b.begun ≤ ortho)
    (hs : b.onSatelliteImage = false) (hp : b.excludedPlace = false) (hr : b.requestInTime = true)
    (h8 : meetsArticle8 b) : Collide (mayLegalise ortho) planningLawApplies b :=
  ⟨mayLegalise_applies ortho b hu hb hp hr h8, Norm.applies_of_no_exceptions rfl ⟨hu, hs⟩,
    ⟨.legalise, rfl, fun h => Handling.noConfusion h⟩⟩

theorem unsettled (ortho : Nat) (h1 : 20220101 ≤ ortho) (h2 : ortho ≤ 20221231) :
    ¬ Settled (mayLegalise ortho) planningLawApplies ∧ ¬ Settled planningLawApplies (mayLegalise ortho) := by
  refine unsettled_within_act_of_incomparable rfl ?_ ?_ (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)
  · refine not_moreSpecific_of (t := oldHouse) ⟨rfl, ?_⟩ (fun h => Bool.noConfusion h.2)
    show 19900601 ≤ ortho
    omega
  · refine not_moreSpecific_of (t := newHouse) ⟨rfl, rfl⟩ (fun h => ?_)
    have h' : 20230601 ≤ ortho := h.2
    omega

/-- The witness in words: a house begun without a permit in 2015 is on the orthophoto images of 2022 and not on the satellite
image of 2007; its owner files a request in time, it stands in no excluded place and meets čl. 8. Čl. 3 st. 1 lets the authority
legalise it. Čl. 5 st. 5 has the authority apply the spatial planning law, under which it is removed. The theorem holds for
whichever day of 2022 the images were made, if the authority finds the two open terms of čl. 8 met. -/
theorem conflict (ortho : Nat) (h1 : 20220101 ≤ ortho) (h2 : ortho ≤ 20221231)
    (ht : Determined [publicInterest, environment] house) :
    GenuineConflict (mayLegalise ortho) planningLawApplies := by
  have hb : house.begun ≤ ortho := by
    show 20150601 ≤ ortho
    omega
  exact ⟨house, collide_of ortho house rfl hb rfl rfl rfl
    ⟨ht _ (by simp), rfl, ht _ (by simp), rfl⟩, unsettled ortho h1 h2⟩

/-- Control: a building on the satellite image is under čl. 3 st. 1 alone. -/
theorem apart_if_on_image (ortho : Nat) (b : Building) (h : b.onSatelliteImage = true) :
    ¬ Collide (mayLegalise ortho) planningLawApplies b :=
  fun ⟨_, hb, _⟩ => Bool.noConfusion (h.symm.trans hb.1.2)

/-- Reading 2, not taken: if the satellite image showed exactly what was begun by the day of the orthophoto, nothing would
collide. -/
theorem apart_if_same_image (ortho : Nat) (b : Building) (h : b.begun ≤ ortho → b.onSatelliteImage = true) :
    ¬ Collide (mayLegalise ortho) planningLawApplies b :=
  fun ⟨ha, hb, _⟩ => Bool.noConfusion ((h ha.1.2).symm.trans hb.1.2)

/-- Reading 1, not taken: čl. 3 st. 1 with čl. 5 st. 5 as one more exception. -/
def mayLegaliseNarrowed (ortho : Nat) : Norm Building Handling :=
  { mayLegalise ortho with
    exceptions := { source := legSrc "čl. 5 st. 5", holds := fun b => b.onSatelliteImage = false } ::
      (mayLegalise ortho).exceptions }

theorem apart_if_exception (ortho : Nat) (b : Building) : ¬ Collide (mayLegaliseNarrowed ortho) planningLawApplies b :=
  fun ⟨ha, hb, _⟩ => ha.2 _ (List.mem_cons_self ..) hb.1.2

/-- What reading 1 costs: since a building on the image was begun by the image's day (`image`), only buildings begun by then can be
legalised, whatever later day čl. 3 st. 1 names. -/
theorem later_cutoff_idle_if_exception (ortho image : Nat) (b : Building)
    (himg : b.onSatelliteImage = true → b.begun ≤ image) (h : (mayLegaliseNarrowed ortho).applies b) : b.begun ≤ image := by
  apply himg
  cases hs : b.onSatelliteImage with
  | true => rfl
  | false => exact absurd hs (h.2 _ (List.mem_cons_self ..))

/-- Reading 3, not taken: each provision as a norm of the amending law that last wrote its words on the image, 17/23 (published
3 November 2023) and 10/11 (published 12 July 2011), both in force on the eighth day after publication. -/
def cutoffOf2023 (ortho : Nat) : Norm Building Handling :=
  { mayLegalise ortho with
    source := { legSrc "čl. 3 st. 1" with act := "Zakon o izmjenama …, 17/23" }
    enacted := 20231111 }

def imageClauseOf2011 : Norm Building Handling :=
  { planningLawApplies with
    source := { legSrc "čl. 5 st. 5" with act := "Zakon o izmjenama i dopunama …, 10/11" }
    enacted := 20110720 }

/-- Under that reading the later cut-off prevails and there is no defect. -/
theorem settled_if_ordered_by_amendments (ortho : Nat) (h2 : ortho ≤ 20221231) :
    Settled (cutoffOf2023 ortho) imageClauseOf2011 := by
  have hact : (cutoffOf2023 ortho).source.act ≠ imageClauseOf2011.source.act := by
    show "Zakon o izmjenama …, 17/23" ≠ "Zakon o izmjenama i dopunama …, 10/11"
    decide
  have hday : imageClauseOf2011.enacted < (cutoffOf2023 ortho).enacted := by
    show 20110720 < 20231111
    decide
  refine ⟨⟨.posterior, rfl, rfl, rfl, hact, by decide, hday⟩, ?_⟩
  intro β hp
  cases β with
  | specialis =>
    have h' : 20230601 ≤ ortho := (hp.2.2.1 newHouse ⟨rfl, rfl⟩).2
    omega
  | posterior => exact absurd hp.2.2.2.2 (Nat.lt_asymm hday)
  | express =>
    cases hp with
    | inl h => exact h
    | inr h => exact h.1
  | superior =>
    rcases hp.1 with ⟨_, h⟩ | ⟨h, _⟩ | h
    · exact Nat.lt_irrefl _ h
    · exact Jurisdiction.noConfusion h
    · exact h

end BihLaw.Findings.Bih0945
