import BihLaw.Defeasible

/-!
# BIH-3339: election rally notified 24 hours before (Izborni zakon BiH čl. 7.1b) vs notice 72 hours before and an approval (HNK Zakon o javnom okupljanju čl. 3 st. 1, čl. 5 st. 1)

Formalized in MH-2366. This module also holds what BIH-3340 to 3343 (Kanton 10, Srednjobosanski, Zapadnohercegovački, Posavski) share: the situation
and conduct types, the state norm and the shape of the cantonal duty.

**The state law** ("IZ"): Izborni zakon Bosne i Hercegovine, Službeni glasnik BiH 23/01 to 24/24, read in the technical consolidated text of May 2024.
* čl. 7.1b st. 1: 'Političke stranke, koalicije, liste nezavisnih kandidata i nezavisni kandidati imaju pravo: … b) organizirati i održavati javne skupove
  na kojima mogu slobodno iznositi svoje stavove kako bi stekli podršku birača'.
* čl. 7.1b st. 2: 'Za javni skup iz tačke b) prethodnog stava nije potrebno odobrenje nadležnog organa, s tim što je organizator dužan dvadeset i četiri
  (24) sata prije održavanja takvog skupa o tome obavijestiti organ nadležan za održavanje javnog reda i mira.'

**The law of Hercegovačko-neretvanski kanton** ("HNK"): Zakon o javnom okupljanju, Službene novine Hercegovačko-neretvanskog kantona 4/00, 13/08.
* čl. 2 st. 1: public gatherings are those 'na otvorenom ili zatvorenom prostoru organizovana radi ostvarivanja zabavnih, … ili drugih interesa građana te
  protesti, … i druga slična javna okupljanja organizovana u svrhu javnog izražavanja misli ili ostvarivanja političkih interesa građana.'
* čl. 3 st. 1: 'Javno okupljanje mora se prijaviti, a prijava mora stići nadležnoj policijskoj upravi …, najkasnije 72 sata prije početka njegovog
  održavanja.' St. 2 frees seven kinds, among them '4) uobičajeni sastanci i seminari i druga slična okupljanja koja se održavaju u zatvorenom prostoru i
  na kojima pristup nije svakome dopušten' and '7) uobičajeni sastanci i okrugli stolovi registrovanih političkih stranaka i udruženja građana, koji se
  održavaju u zatvorenom prostoru'. The others (rites, customary festivities, funerals, trade union matters, a host's usual culture and sport) are no rally.
* čl. 5 st. 1: 'Policijska uprava izdaje rješenje o odobrenju održavanja javnog okupljanja, nakon što utvrdi da su ispunjeni uslovi propisani ovim Zakonom.'

**Is a rally a gathering of the cantonal law? Yes.** The rally of čl. 7.1b is a public meeting at which the party states its views to win voters: a
gathering held to express opinions publicly and to pursue political interests (`rally_is_gathering`). The law does not mention elections.

**Is the state's 24 hours the whole condition or only a minimum? The whole condition.** St. 2 frees the rally from approval and then names the one thing
the organiser owes the police ('s tim što'). St. 3 builds on it: among rival organisers the first to notify has the place, and the authority says so within
12 hours of the notice, which fits a notice of 24 hours. It is the same notice, to the same authority, about the same gathering. If it is read as a
minimum beside a longer local notice, nothing collides (`no_conflict_if_minimum`).

Modelling choices.
* Situation: a gathering planned on public ground by day of the campaign (IZ čl. 1.1a tač. 7). Private ground, which needs the owner's consent, traffic
  permits and bans on the ground of danger are outside the question.
* Conduct: whether the gathering is held, how many hours before it the police had the notice, and whether they approved it. Not holding it honours every
  norm; so does a notice given in the canton's time (`shared_conduct`). Hence a permission against a duty.

**Priority.** A state and a cantonal law: neither the later nor the special rule orders them, and neither yields to the other.
-/

namespace BihLaw.Findings.Bih3339

open BihLaw

/-! ## Shared types -/

inductive Organiser where
  /-- 'političke stranke' -/
  | party
  /-- 'koalicije' -/
  | coalition
  /-- 'liste nezavisnih kandidata' -/
  | list
  /-- 'nezavisni kandidati' -/
  | independentCandidate
  /-- anyone else -/
  | other
  deriving DecidableEq, Repr

/-- A gathering planned on public ground, or in premises, in the days of the campaign. -/
structure Gathering where
  /-- The canton in which it is to be held. -/
  canton : String
  organiser : Organiser
  /-- The people present publicly state opinions or convey messages they share. -/
  publicViews : Bool
  /-- They do so to win the support of voters. -/
  toWinVoters : Bool
  /-- Without violence. -/
  nonviolent : Bool
  /-- The place is open to anyone (not a closed circle). -/
  openToAll : Bool
  /-- It is held in a closed space ('zatvoreni prostor'). -/
  closedSpace : Bool
  /-- The place is within sight and hearing of the target of the gathering. -/
  nearTarget : Bool
  /-- It is a direct response to an event in society, not planned ('spontano'). -/
  spontaneous : Bool
  /-- The organiser could not give the notice in the ordinary time for reasons not foreseeable when organising. -/
  unforeseenReasons : Bool
  /-- Another organiser was the first to notify the police in writing of a gathering at the same place and time. -/
  rivalFirst : Bool := false
  deriving Repr

/-- What the organiser does. -/
structure Conduct where
  held : Bool
  /-- Hours between the arrival of the notice at the police and the gathering; 0 = no notice. -/
  noticeHours : Nat
  approved : Bool
  deriving Repr

/-! ## The state norm -/

def stateSource : Source :=
  { jurisdiction := .state, rank := .law, act := "Izborni zakon Bosne i Hercegovine",
    gazette := "Službeni glasnik BiH 23/01, 7/02, 9/02, 20/02, 25/02, 4/04, 20/04, 25/05, 52/05, 65/05, 77/05, 11/06, 24/06, 32/07, 33/08, 37/08, 32/10, 18/13, 7/14, 31/16, 41/20, 38/22, 51/22, 67/22, 24/24",
    article := "čl. 7.1b st. 1 tač. b, st. 2" }

/-- The rally of IZ čl. 7.1b st. 1 tač. b: an organiser the paragraph names, a public meeting, views stated freely, to win the support of voters. -/
def IsRally (g : Gathering) : Prop :=
  g.organiser ≠ .other ∧ g.openToAll = true ∧ g.publicViews = true ∧ g.toWinVoters = true

/-- IZ čl. 7.1b st. 3: 'Ako su dva ili više organizatora najavili nadležnom organu održavanje javnog skupa na istom mjestu i u isto vrijeme, pravo na
održavanje javnog skupa na tom mjestu i u zatraženo vrijeme imat će organizator koji je prvi pismeno obavijestio nadležni organ'. An organiser who came second
has no right to that place and time. Added in the cross-check (MH-2494). -/
def rivalNotifiedFirst : Exception Gathering :=
  { source := { stateSource with article := "čl. 7.1b st. 3" }, holds := fun g => g.rivalFirst = true }

/-- IZ čl. 7.1b st. 1 tač. b with st. 2 (quoted above), except where st. 3 gives the place to another. Allowed: holding the rally with a notice at least 24 hours before, approved or not. `enacted` is left
out: it decides nothing between two legal orders. -/
def stateRally : Norm Gathering Conduct :=
  { source := stateSource
    scope := IsRally
    exceptions := [rivalNotifiedFirst]
    deontic := .permission fun _ c => c.held = true ∧ 24 ≤ c.noticeHours }

theorem stateRally_applies {g : Gathering} (hr : IsRally g) (hf : g.rivalFirst = false) : stateRally.applies g := by
  refine ⟨hr, fun e he => ?_⟩
  cases he with
  | head => exact fun hh => Bool.false_ne_true (hf.symm.trans hh)
  | tail _ h => cases h

/-- The other reading of the 24 hours: only a minimum the organiser owes, beside whatever local law asks. -/
def stateMinimum : Norm Gathering Conduct :=
  { stateRally with deontic := .duty fun _ c => c.held = true → 24 ≤ c.noticeHours }

/-! ## The shape of a cantonal duty to notify -/

/-- A cantonal law that asks for a notice. `need g` is the number of hours it asks for in `g`. Compliant: the gathering is not held, or the notice arrived
at least that long before. -/
def notify (src : Source) (inForce : Nat) (sc : Gathering → Prop) (es : List (Exception Gathering)) (need : Gathering → Nat) :
    Norm Gathering Conduct :=
  { source := src
    enacted := inForce
    scope := sc
    exceptions := es
    deontic := .duty fun g c => c.held = true → need g ≤ c.noticeHours }

/-- Held after a notice exactly 24 hours before, without an approval. -/
def dayBefore : Conduct := { held := true, noticeHours := 24, approved := false }

/-- Where a rally falls under the cantonal duty and that duty asks for more than 24 hours, the two are in genuine conflict. -/
theorem genuine_of_canton {n : Norm Gathering Conduct} {src : Source} {d : Nat} {sc : Gathering → Prop} {es : List (Exception Gathering)}
    {need : Gathering → Nat} (hn : n = notify src d sc es need) (canton : String) (hj : src.jurisdiction = .canton canton)
    (g : Gathering) (hr : IsRally g) (hf : g.rivalFirst = false) (ha : n.applies g) (hlong : 24 < need g) :
    GenuineConflict stateRally n := by
  subst hn
  refine ⟨g, ⟨stateRally_applies hr hf, ha, dayBefore, ⟨rfl, Nat.le_refl _⟩, fun h => ?_⟩,
    unsettled_of_order_ne ?_ (fun h => h) (fun h => h)⟩
  · exact Nat.lt_irrefl _ (Nat.lt_of_lt_of_le hlong (h rfl))
  · show Jurisdiction.state ≠ src.jurisdiction
    rw [hj]; exact Jurisdiction.noConfusion

/-- If the state's 24 hours were only a minimum, a longer cantonal notice would stand beside it: one conduct honours both. -/
theorem no_conflict_if_minimum (src : Source) (d : Nat) (sc : Gathering → Prop) (es : List (Exception Gathering)) (need : Gathering → Nat) :
    ¬ GenuineConflict stateMinimum (notify src d sc es need) :=
  fun ⟨g, ⟨_, _, h⟩, _⟩ =>
    h { held := true, noticeHours := 24 + need g, approved := true }
      ⟨fun _ => Nat.le_add_right _ _, fun _ => Nat.le_add_left _ _⟩

/-- A rally notified early enough for the canton is allowed by the state law and honours the canton's: the finding is about the days in between. -/
theorem shared_conduct (src : Source) (d : Nat) (sc : Gathering → Prop) (es : List (Exception Gathering)) (need : Gathering → Nat) (g : Gathering)
    (c : Conduct) (hc : c.held = true) (h24 : 24 ≤ c.noticeHours) (hneed : need g ≤ c.noticeHours) :
    (c.held = true ∧ 24 ≤ c.noticeHours) ∧
      ∃ f, (notify src d sc es need).deontic = .duty f ∧ f g c :=
  ⟨⟨hc, h24⟩, _, rfl, fun _ => hneed⟩

/-- A party's rally on the square before the town hall, planned some days ahead, aimed at the town's voters and authorities. -/
def rallyOnSquare (canton : String) : Gathering :=
  { canton, organiser := .party, publicViews := true, toWinVoters := true, nonviolent := true, openToAll := true, closedSpace := false,
    nearTarget := true, spontaneous := false, unforeseenReasons := false }

theorem rallyOnSquare_isRally (canton : String) : IsRally (rallyOnSquare canton) :=
  ⟨fun h => Organiser.noConfusion h, rfl, rfl, rfl⟩

/-! ## Hercegovačko-neretvanski kanton -/

def hnkSource (article : String) : Source :=
  { jurisdiction := .canton "Hercegovačko-neretvanski", rank := .law, act := "Zakon o javnom okupljanju",
    gazette := "Službene novine Hercegovačko-neretvanskog kantona 4/00, 13/08", article := article }

/-- HNK čl. 2 st. 1 (quoted above), the part a rally can meet: held in the canton, to express opinions publicly. Open or closed space alike. -/
def hnkGathering (g : Gathering) : Prop :=
  g.canton = "Hercegovačko-neretvanski" ∧ g.publicViews = true

/-- HNK čl. 3 st. 2 tač. 4 and 7 (quoted above): usual meetings in a closed space. Written wider than the text, for everything in a closed space, so
that nothing doubtful is left in the duty. -/
def hnkClosed : Exception Gathering :=
  { source := hnkSource "čl. 3 st. 2 tač. 4 i 7", holds := fun g => g.closedSpace = true }

/-- HNK čl. 3 st. 1 (quoted above): the notice arrives 72 hours before at the latest. In force 1. 8. 2000 (čl. 21). -/
def hnkNotice : Norm Gathering Conduct :=
  notify (hnkSource "čl. 3 st. 1") 20000801 hnkGathering [hnkClosed] (fun _ => 72)

/-- HNK čl. 5 st. 1 (quoted above): a gathering is held only when the police approved it. The article orders the police to give the approval; that the
organiser needs it is an inference from 'rješenje o odobrenju održavanja'. The finding's theorem does not rest on it. -/
def hnkApproval : Norm Gathering Conduct :=
  { source := hnkSource "čl. 5 st. 1"
    enacted := 20000801
    scope := hnkGathering
    exceptions := [hnkClosed]
    deontic := .duty fun _ c => c.held = true → c.approved = true }

/-- Every rally of the state law held in the canton is a gathering of the cantonal law. -/
theorem rally_is_gathering (g : Gathering) (h : IsRally g) (hc : g.canton = "Hercegovačko-neretvanski") : hnkGathering g :=
  ⟨hc, h.2.2.1⟩

theorem hnk_applies (g : Gathering) (h : hnkGathering g) (ho : g.closedSpace = false) : hnkNotice.applies g := by
  refine ⟨h, fun e he => ?_⟩
  cases he with
  | head => exact fun hh => Bool.false_ne_true (ho.symm.trans hh)
  | tail _ h => cases h

/-- The witness in words: a party tells the police of Mostar 24 hours before that it will hold a rally on the square before the town hall, and holds it. IZ
čl. 7.1b allows that; under HNK čl. 3 st. 1 the notice had to arrive 72 hours before. -/
theorem conflict : GenuineConflict stateRally hnkNotice :=
  genuine_of_canton rfl "Hercegovačko-neretvanski" rfl (rallyOnSquare "Hercegovačko-neretvanski") (rallyOnSquare_isRally _) rfl
    (hnk_applies _ ⟨rfl, rfl⟩ rfl) (by decide)

/-- The approval alone: even a rally notified 80 hours before may be held without one under IZ čl. 7.1b st. 2, and not under HNK čl. 5 st. 1. -/
theorem conflict_approval : GenuineConflict stateRally hnkApproval :=
  ⟨rallyOnSquare "Hercegovačko-neretvanski",
    ⟨stateRally_applies (rallyOnSquare_isRally _) rfl, hnk_applies _ ⟨rfl, rfl⟩ rfl,
      { held := true, noticeHours := 80, approved := false }, ⟨rfl, by decide⟩, fun h => Bool.false_ne_true (h rfl)⟩,
    unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) (fun h => h) (fun h => h)⟩

/-- A meeting in a closed space collides with nothing. -/
theorem no_collision_in_closed_space (g : Gathering) (h : g.closedSpace = true) : ¬ Collide stateRally hnkNotice g :=
  not_collide_of_defeated_right ⟨hnkClosed, List.Mem.head _, h⟩

end BihLaw.Findings.Bih3339
