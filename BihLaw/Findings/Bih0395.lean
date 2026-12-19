import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0395 (rejected): the director of the USK Police Administration finally sentenced to a fine for a criminal offence: the appointing body 'razriješit će ga' (Zakon o policijskim službenicima Unsko-sanskog kantona čl. 62 tač. e) vs dismissal by the Government only on the Independent Board's proposal, for a prison sentence (Zakon o unutrašnjim poslovima Unsko-sanskog kantona čl. 28 st. 3, čl. 51, 51a, 52, 53)

Rejected in MH-641.

Zakon o policijskim službenicima Unsko-sanskog kantona (Službeni glasnik Unsko-sanskog kantona 27/24 – prečišćeni
tekst; the act 14/06, in force on 13. 9. 2006), čl. 62: 'Nadležni organ koji imenuje direktora Uprave policije
razriješit će ga sa dužnosti prije isteka mandata: … e) ukoliko je njemu izrečena pravomoćna kazna za krivično djelo.'
čl. 60: the law on the police organ sets 'postupak i nadležno tijelo koje će odabrati i imenovati direktora Uprave
policije'. čl. 122 st. 1 tač. g: employment ends on a final prison sentence of three months or more.

Zakon o unutrašnjim poslovima Unsko-sanskog kantona (Službeni glasnik Unsko-sanskog kantona 13/16, 16/17, 8/24; the act
13/16, published on 1. 9. 2016, in force on the eighth day, 9. 9. 2016, čl. 101), čl. 46 st. 1: the Government appoints
the director. čl. 28 st. 3: 'Nezavisni odbor je nezavisno tijelo Skupštine Kantona koje provodi postupak izbora i
razrješenja direktora Uprave policije …'. čl. 51: 'Nezavisni odbor podnosi prijedlog za razrješenje policijskog komesara
Vladi Kantona u sljedećim slučajevima: … g) ukoliko je izrečena pravomoćna kazna zatvora za krivično djelo ili h) ukoliko
su ispunjeni uvjeti za prestanak radnog odnosa propisani Zakonom o policijskim službenicima Unsko-sanskog kantona.'
čl. 51a: the minister may propose instead, 'ali samo kada nastupi uvjet iz člana 51. tačka d), f) i g)'. čl. 52 st. 2:
the Government decides 'o razrješenju ili o odbijanju prijedloga'. čl. 53: the minister's initiative for poor
performance of čl. 26 st. 3 tač. b and t.

**The collision, on the reading that the ZUP procedure is exclusive.** The ZUP nowhere says 'only', but it gives the
Board the dismissal procedure (čl. 28 st. 3), closes the minister's alternative with 'ali samo kada' (čl. 51a) and lets
the Government decide on a proposal (čl. 52). Read so, the Government may not dismiss the director without a ground of
čl. 51, 51a or 53. A final fine is no such ground: tač. g names only a prison sentence, tač. h only the ZPS
conditions for the end of employment (for a criminal penalty, a prison sentence of three months or more), and čl. 51a
and 53 only tač. d, f, g and poor performance. So a director finally fined
must be dismissed under ZPS čl. 62 tač. e and may not be under the ZUP (`collide`).

**Why it is no defect.** The two laws are of one legal order and rank and are different acts, so *lex posterior*
orders them, and *lex specialis* does not point the other way: their conditions cross (a prison sentence is a case of
ZPS čl. 62 tač. e and not of the ZUP prohibition; a director with no ground and no penalty is a case of the ZUP
prohibition only). ZPS čl. 62 tač. e is a rule of the act of 2006: the amending law 8/24 (item 314, in force on
16. 3. 2024 like the ZUP's amending law of the same day) touched čl. 62 only by its čl. 37, which in 'članu 62.' and
many other articles replaces the words 'policijski komesar' by 'direktor Uprave policije' (read in the gazette issue
8/24 for this module); it renamed the office and wrote no rule. The ZUP's rule (čl. 28 st. 3, 51, 52) is of 2016; čl. 51a
(8/24) only adds the minister's alternative, and whether the ZUP norm is dated 2016 or 2024 the ZPS rule is the earlier.
So the ZUP prevails (`settled`). The earlier amending laws of the ZPS (5/08, 3/14, 31/18) were not read
(corpus/canton-unsko-sanski/zakon-o-policijskim-sluzbenicima-unsko-sanskog-kantona/meta.json), so whether one of them
wrote tač. e is not known; it does not matter: for **every** date of the ZPS rule other than the ZUP's, one of the two
is the later and the pair is settled (`not_genuine_any_date`). Only the same date would leave it genuine, and no amending law of the ZPS
entered into force on 9. 9. 2016 (they are of 2008, 2014, 2018 and 2024).

**The other reading.** If the ZUP procedure is not exclusive, ZPS čl. 62 itself empowers and obliges the Government, the
ZUP forbids nothing in the case, and there is no collision at all. On neither reading is there a genuine conflict.

The milder pair the candidate named (a proposal on the director's own request, ZPS čl. 62 tač. a 'razriješit će ga' vs
the Government's power to refuse, ZUP čl. 52 st. 2) has the same two laws and is settled the same way.
-/

namespace BihLaw.Findings.Bih0395

/-- The director of the Police Administration of Unsko-sanski kanton during the mandate. -/
structure Director where
  /-- A final criminal penalty of any kind was imposed on him ('pravomoćna kazna za krivično djelo', ZPS čl. 62 tač. e). -/
  finalCriminalPenalty : Bool
  /-- The penalty is a prison sentence ('pravomoćna kazna zatvora', ZUP čl. 51 tač. g). -/
  prisonSentence : Bool
  /-- Another ground for a proposal or initiative holds: ZUP čl. 51 tač. a–f or h, or čl. 53 st. 2. -/
  otherGround : Bool
  deriving Repr

/-- Conduct: whether the Government dismisses the director before the end of the mandate. -/
abbrev Dismissed := Bool

/-- ZPS čl. 62 tač. e, dated by the act that wrote it (`date`, `YYYYMMDD`). -/
def zps (date : Nat) : Norm Director Dismissed :=
  { source :=
      { jurisdiction := .canton "Unsko-sanski", rank := .law,
        act := "Zakon o policijskim službenicima Unsko-sanskog kantona",
        gazette := "Službeni glasnik Unsko-sanskog kantona 27/24 – prečišćeni tekst",
        article := "čl. 62 tač. e" }
    enacted := date
    scope := fun d => d.finalCriminalPenalty = true
    deontic := .duty fun _ dismissed => dismissed = true }

/-- The act 14/06 entered into force on 13 September 2006 (meta.json, 'Dates read in the gazette archive'). -/
def zpsAct : Nat := 20060913

/-- ZUP čl. 28 st. 3, čl. 51, 51a, 52, 53, on the exclusive reading: without a ground of čl. 51, 51a or 53 nobody may
propose the dismissal and the Government may not dismiss.

Conditions encoded: no final prison sentence and no other ground. Compliant: the director is not dismissed. -/
def zup : Norm Director Dismissed :=
  { source :=
      { jurisdiction := .canton "Unsko-sanski", rank := .law,
        act := "Zakon o unutrašnjim poslovima Unsko-sanskog kantona",
        gazette := "Službeni glasnik Unsko-sanskog kantona 13/16, 16/17, 8/24",
        article := "čl. 28 st. 3, čl. 51, čl. 51a, čl. 52, čl. 53" }
    enacted := 20160909
    scope := fun d => d.prisonSentence = false ∧ d.otherGround = false
    deontic := .duty fun _ dismissed => dismissed = false }

/-- A director finally fined for a criminal offence, with no other ground. -/
def fined : Director := { finalCriminalPenalty := true, prisonSentence := false, otherGround := false }

/-- A director finally sentenced to prison: under ZPS čl. 62 tač. e, not under the ZUP prohibition. -/
def imprisoned : Director := { finalCriminalPenalty := true, prisonSentence := true, otherGround := false }

/-- A director with no penalty and no ground: under the ZUP prohibition only. -/
def blameless : Director := { finalCriminalPenalty := false, prisonSentence := false, otherGround := false }

/-- The raw collision: a director finally fined must be dismissed under the ZPS and may not be under the ZUP. -/
theorem collide (date : Nat) : Collide (zps date) zup fined :=
  ⟨Norm.applies_of_no_exceptions rfl rfl, Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩,
    fun _ ⟨h1, h2⟩ => Bool.noConfusion (h1.symm.trans h2)⟩

theorem zps_not_moreSpecific (date : Nat) : ¬ MoreSpecific (zps date) zup :=
  not_moreSpecific_of (t := imprisoned) rfl (fun h => Bool.noConfusion h.1)

theorem zup_not_moreSpecific (date : Nat) : ¬ MoreSpecific zup (zps date) :=
  not_moreSpecific_of (t := blameless) ⟨rfl, rfl⟩ (fun h => Bool.noConfusion h)

/-- Neither norm prevails over the other by `superior` (one legal order and rank) or `express` (no clause). -/
theorem not_superior_express (date : Nat) :
    (¬ PrevailsBy .superior (zps date) zup ∧ ¬ PrevailsBy .express (zps date) zup) ∧
      (¬ PrevailsBy .superior zup (zps date) ∧ ¬ PrevailsBy .express zup (zps date)) := by
  refine ⟨⟨?_, ?_⟩, ?_, ?_⟩
  · intro ⟨h, _⟩
    rcases h with ⟨_, h⟩ | ⟨h, _⟩ | h
    · exact Nat.lt_irrefl _ h
    · exact Jurisdiction.noConfusion h
    · exact h
  · intro h
    rcases h with h | ⟨h, _⟩ <;> exact h
  · intro ⟨h, _⟩
    rcases h with ⟨_, h⟩ | ⟨h, _⟩ | h
    · exact Nat.lt_irrefl _ h
    · exact Jurisdiction.noConfusion h
    · exact h
  · intro h
    rcases h with h | ⟨h, _⟩ <;> exact h

/-- Two acts. -/
theorem acts_ne (date : Nat) : zup.source.act ≠ (zps date).source.act := by
  show "Zakon o unutrašnjim poslovima Unsko-sanskog kantona" ≠ "Zakon o policijskim službenicima Unsko-sanskog kantona"
  decide

/-- If the ZPS rule is the earlier, *lex posterior* settles the pair for the ZUP. -/
theorem settled_of_lt (date : Nat) (h0 : 0 < date) (hlt : date < 20160909) : Settled zup (zps date) := by
  refine ⟨⟨.posterior, rfl, rfl, rfl, acts_ne date, h0, hlt⟩, ?_⟩
  intro β hp
  cases β with
  | specialis => exact zps_not_moreSpecific date hp.2.2
  | posterior => exact Nat.lt_asymm hlt hp.2.2.2.2
  | superior => exact (not_superior_express date).1.1 hp
  | express => exact (not_superior_express date).1.2 hp

/-- If the ZPS rule is the later, *lex posterior* settles the pair for the ZPS. -/
theorem settled_of_gt (date : Nat) (hgt : 20160909 < date) : Settled (zps date) zup := by
  refine ⟨⟨.posterior, rfl, rfl, rfl, fun h => acts_ne date h.symm, by decide, hgt⟩, ?_⟩
  intro β hp
  cases β with
  | specialis => exact zup_not_moreSpecific date hp.2.2
  | posterior => exact Nat.lt_asymm hgt hp.2.2.2.2
  | superior => exact (not_superior_express date).2.1 hp
  | express => exact (not_superior_express date).2.2 hp

/-- The ZPS rule as written by the act of 2006: settled for the ZUP. -/
theorem settled : Settled zup (zps zpsAct) := settled_of_lt zpsAct (by decide) (by decide)

/-- The rejection: no genuine conflict. -/
theorem not_genuine : ¬ GenuineConflict (zps zpsAct) zup :=
  fun ⟨_, h⟩ => not_genuine_of_settled (Or.inr settled) h

/-- Whatever act wrote ZPS čl. 62 tač. e, if its date is not the ZUP's, the pair is no genuine conflict. -/
theorem not_genuine_any_date (date : Nat) (h0 : 0 < date) (hne : date ≠ 20160909) :
    ¬ GenuineConflict (zps date) zup := by
  intro ⟨_, hg⟩
  rcases Nat.lt_or_gt_of_ne hne with hlt | hgt
  · exact not_genuine_of_settled (Or.inr (settled_of_lt date h0 hlt)) hg
  · exact not_genuine_of_settled (Or.inl (settled_of_gt date hgt)) hg

end BihLaw.Findings.Bih0395
