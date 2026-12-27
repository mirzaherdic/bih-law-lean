import BihLaw.Defeasible

/-!
# BIH-3743, cross-check (MH-2557)

Who may be a delegate in the House of Peoples of the Parliamentary Assembly of BiH. Formalized from the articles only,
before the first module was opened.

* Ustav BiH čl. IV st. 1: 'Dom naroda se sastoji od 15 delegata, od kojih su dvije trećine iz Federacije (uključujući pet
  Hrvata i pet Bošnjaka) i jedna trećina iz Republike Srpske (pet Srba).' Two thirds of fifteen are ten, so the five
  Croats and five Bosniaks fill the Federation's part, and the five Serbs that of Republika Srpska: 'uključujući' leaves
  no seat over.
* Izborni zakon BiH čl. 9.12 repeats it; čl. 9.12a and 9.12c: the Bosniak and Croat delegates are nominated and elected by
  the Bosniak and Croat delegates of the Federation's House of Peoples, the five Serbs by the National Assembly.
* Protokol 12 čl. 1 st. 1: 'Uživanje svih prava utvrđenih zakonom osigurano je bez diskriminacije po bilo kojem osnovu
  kao što je pol, rasa, boja kože, jezik, vjeroispovijest, političko ili drugo mišljenje, nacionalno ili socijalno
  porijeklo, veza sa nekom nacionalnom manjinom, imovinsko stanje, rođenje ili drugi status.' Ustav BiH čl. II st. 2:
  the rights of the Convention and its protocols 'se direktno primjenjuju u Bosni i Hercegovini. Ovi akti imaju
  prioritet nad svim ostalim zakonima.'
* Ustav BiH čl. II st. 4: 'Uživanje prava i sloboda, predviđenih u ovom članu ili u međunarodnim sporazumima navedenim
  u Aneksu I ovog Ustava, osigurano je svim licima u Bosni i Hercegovini bez diskriminacije po bilo kojem osnovu kao
  što je … nacionalno ili socijalno porijeklo, povezanost sa nacionalnom manjinom, … ili drugi status.' Aneks I tač. 7
  names the International Covenant on Civil and Political Rights, whose čl. 25 gives every citizen the right, 'bez
  ikakve diskriminacije pomenute u članu 2. i bez neosnovanih organičenja', to take part in public affairs, to be
  elected, and to enter the public service on equal terms.

Reading. The Protocol guarantees the right to be elected, Izborni zakon čl. 1.4 st. 1, with the nomination of čl. 9.12c. That
right is given 'u skladu s odredbama ovog zakona'; the guarantee is read as reaching the bounds the law draws by
national origin, for otherwise a law could discriminate by the way it words the right. That is an inference:
`no_conflict_if_law_bounds_right` is the other reading. Whether the exclusion is discrimination is an open term.
-/

namespace BihLaw.Findings.Bih3743CrossCheck

open BihLaw

/-- The declared people; `other` is a member of the Others or of a national minority, or a person who declares as none
of the three. -/
inductive People where
  | bosniak
  | croat
  | serb
  | other
  deriving DecidableEq

inductive Entity where
  | federation
  | republikaSrpska
  deriving DecidableEq

/-- The office sought: a seat in the House of Peoples of the Parliamentary Assembly of BiH, or some other public office, with whether the person is kept
out of it by national origin. -/
inductive Office where
  | seat
  | another (barredByOrigin : Bool)
  deriving DecidableEq

structure Situation where
  office : Office
  people : People
  /-- The entity the delegate would come from ('iz Federacije', 'iz Republike Srpske'). -/
  entity : Entity
  /-- Every condition for the office other than national origin and entity is met: a citizen of eighteen on the voters'
  register (čl. 1.4), under none of the bans of čl. 1.6 to 1.8 or of Ustav BiH čl. IX st. 1, and a body or delegate ready
  to nominate the person. -/
  otherConditionsMet : Bool

/-- `takesPart`: the person is nominated as a delegate and may be elected. -/
inductive Conduct where
  | takesPart
  | staysOut
  deriving DecidableEq

/-- The seats: a Bosniak or a Croat from the Federation, a Serb from Republika Srpska. -/
def Eligible (s : Situation) : Prop :=
  (s.entity = .federation ∧ (s.people = .bosniak ∨ s.people = .croat)) ∨
    (s.entity = .republikaSrpska ∧ s.people = .serb)

instance (s : Situation) : Decidable (Eligible s) := by unfold Eligible; infer_instance

/-- The person is kept out by national origin (for this seat, alone or together with the entity). -/
def KeptOutByOrigin (s : Situation) : Prop :=
  match s.office with
  | .seat => ¬ Eligible s
  | .another b => b = true

def protocolSource : Source where
  jurisdiction := .state
  rank := .law
  act := "Protokol broj 12 uz Konvenciju za zaštitu ljudskih prava i osnovnih sloboda"
  gazette := "Službeni glasnik BiH – Međunarodni ugovori 8/03"
  article := "čl. 1 st. 1"

def seatSource : Source where
  jurisdiction := .state
  rank := .constitution
  act := "Ustav Bosne i Hercegovine"
  gazette := "Aneks 4 Općeg okvirnog sporazuma za mir u Bosni i Hercegovini (14. 12. 1995.); Amandman I: Službeni glasnik BiH 25/09"
  article := "čl. IV st. 1"

def equalitySource : Source where
  jurisdiction := .state
  rank := .constitution
  act := "Ustav Bosne i Hercegovine"
  gazette := "Aneks 4 Općeg okvirnog sporazuma za mir u Bosni i Hercegovini (14. 12. 1995.); Amandman I: Službeni glasnik BiH 25/09"
  article := "čl. II st. 4"

def electionLawSource : Source where
  jurisdiction := .state
  rank := .law
  act := "Izborni zakon Bosne i Hercegovine"
  gazette := "Službeni glasnik BiH 23/01, 7/02, 9/02, 20/02, 25/02, 4/04, 20/04, 25/05, 52/05, 65/05, 77/05, 11/06, 24/06, 32/07, 33/08, 37/08, 32/10, 18/13, 7/14, 31/16, 41/20, 38/22, 51/22, 67/22, 24/24"
  article := "čl. 9.12"

/-- 'Bez diskriminacije': whether the difference in treatment has no sufficient reason. The texts do not say when it
has one (the Protocol's preamble only speaks of a 'cilj i razumno opravdanje'), so a court decides. -/
def discrimination : OpenTerm Situation where
  term := "bez diskriminacije"
  source := protocolSource
  decidedBy := "the courts: the Constitutional Court of BiH and the European Court of Human Rights"
  why := "neither text says when a difference by national origin has an objective and reasonable justification"

/-- What the guarantee allows: someone who meets the other conditions and is kept out by origin alone, in a way that is
discrimination, may take part. -/
def GuaranteeScope (s : Situation) : Prop :=
  s.otherConditionsMet = true ∧ KeptOutByOrigin s ∧ discrimination.Holds s

/-- Protocol 12 čl. 1 st. 1, applied directly (Ustav BiH čl. II st. 2). `outranks`: 'prioritet nad svim ostalim zakonima',
so over laws. Whether also over the Constitution itself is disputed and is not assumed. -/
def protocol : Norm Situation Conduct where
  source := protocolSource
  scope := GuaranteeScope
  outranks src := src.rank = .law
  deontic := .permission fun _ c => c = .takesPart

/-- Ustav BiH čl. II st. 4 with Aneks I tač. 7 (Covenant čl. 25). -/
def equality : Norm Situation Conduct where
  source := equalitySource
  scope := GuaranteeScope
  deontic := .permission fun _ c => c = .takesPart

/-- Ustav BiH čl. IV st. 1. Condition: a seat in the House of Peoples of the Parliamentary Assembly of BiH. Only those the article names take part. It has no
exception. -/
def seatRule : Norm Situation Conduct where
  source := seatSource
  scope s := s.office = .seat
  deontic := .duty fun s c => c = .takesPart → Eligible s

/-- Izborni zakon čl. 9.12: the same rule in the law. -/
def electionLaw : Norm Situation Conduct :=
  { seatRule with source := electionLawSource }

/-- A Roma citizen (one of the Others) in the Federation who meets every other condition. -/
def witness : Situation := ⟨.seat, .other, .federation, true⟩

/-- A Serb in the Federation. -/
def serbInFederation : Situation := ⟨.seat, .serb, .federation, true⟩

/-- A Bosniak in Republika Srpska. -/
def bosniakInRepublikaSrpska : Situation := ⟨.seat, .bosniak, .republikaSrpska, true⟩

theorem collide_of {a b : Norm Situation Conduct} {s : Situation}
    (ha : a.applies s) (hb : b.applies s) (hda : a.deontic = protocol.deontic)
    (hdb : b.deontic = seatRule.deontic) (he : ¬ Eligible s) : Collide a b s := by
  refine ⟨ha, hb, ?_⟩
  rw [hda, hdb]
  exact ⟨.takesPart, rfl, fun h => he (h rfl)⟩

theorem guarantee_of {s : Situation} (ho : s.office = .seat) (hm : s.otherConditionsMet = true)
    (he : ¬ Eligible s) (hd : discrimination.Holds s) : GuaranteeScope s := by
  refine ⟨hm, ?_, hd⟩
  simpa [KeptOutByOrigin, ho] using he

/-- Every person outside the named peoples and entities whose exclusion is discrimination: a collision that no rule
settles (a treaty with the rank of a law against the Constitution, neither yielding). -/
theorem conflict_at (s : Situation) (ho : s.office = .seat) (hm : s.otherConditionsMet = true)
    (he : ¬ Eligible s) (hd : discrimination.Holds s) : GenuineConflictAt protocol seatRule s :=
  ⟨collide_of (Norm.applies_of_no_exceptions rfl (guarantee_of ho hm he hd))
      (Norm.applies_of_no_exceptions rfl ho) rfl rfl he,
    unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)⟩

/-- **The conflict**, if excluding the witness is discrimination. Witness: one of the Others in the Federation, who meets
every other condition. The Protocol lets the person take part, the Constitution keeps them out. -/
theorem conflict (h : Determined [discrimination] witness) : GenuineConflict protocol seatRule :=
  ⟨witness, conflict_at witness rfl rfl (by decide) (h _ (List.mem_singleton.2 rfl))⟩

theorem conflict_serb_in_federation (h : Determined [discrimination] serbInFederation) :
    GenuineConflict protocol seatRule :=
  ⟨_, conflict_at serbInFederation rfl rfl (by decide) (h _ (List.mem_singleton.2 rfl))⟩

theorem conflict_bosniak_in_republika_srpska (h : Determined [discrimination] bosniakInRepublikaSrpska) :
    GenuineConflict protocol seatRule :=
  ⟨_, conflict_at bosniakInRepublikaSrpska rfl rfl (by decide) (h _ (List.mem_singleton.2 rfl))⟩

/-- The election law's rule collides with the Protocol in the same situations, and gives way: čl. II st. 2 ranks the
Protocol above it, so the law is never settled over it. -/
theorem election_law_collides (s : Situation) (ho : s.office = .seat) (hm : s.otherConditionsMet = true)
    (he : ¬ Eligible s) (hd : discrimination.Holds s) :
    Collide protocol electionLaw s ∧ ¬ Settled electionLaw protocol :=
  ⟨collide_of (Norm.applies_of_no_exceptions rfl (guarantee_of ho hm he hd))
      (Norm.applies_of_no_exceptions rfl ho) rfl rfl he,
    fun h => h.2 .superior ⟨Or.inr (Or.inr rfl), fun h => h⟩⟩

/-! ## Within the Constitution: čl. II st. 4 against čl. IV st. 1 -/

/-- An office other than this seat, from which national origin keeps a person. -/
def otherOffice : Situation := ⟨.another true, .other, .federation, true⟩

/-- As written, čl. II st. 4 covers every right and only discrimination, čl. IV st. 1 every person and only this seat: the
conditions cross, so within one act nothing settles the pair. `h'` only says that discrimination is also possible in
another office. -/
theorem conflict_within_constitution (h : Determined [discrimination] witness)
    (h' : discrimination.Holds otherOffice) : GenuineConflict equality seatRule := by
  have hd := h _ (List.mem_singleton.2 rfl)
  refine ⟨witness, collide_of (Norm.applies_of_no_exceptions rfl (guarantee_of rfl rfl (by decide) hd))
    (Norm.applies_of_no_exceptions rfl rfl) rfl rfl (by decide), ?_⟩
  refine unsettled_within_act_of_incomparable rfl ?_ ?_ (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)
  · exact not_moreSpecific_of (t := otherOffice) ⟨rfl, rfl, h'⟩ (fun h => by cases h)
  · refine not_moreSpecific_of (t := ⟨.seat, .bosniak, .federation, true⟩) rfl ?_
    intro hs
    exact hs.2.1 (by decide)

/-- Čl. II st. 4 read as one rule for every office and person, discrimination being part of what it allows. -/
def equalityGeneral : Norm Situation Conduct :=
  { equality with
    scope := fun _ => True
    deontic := .permission fun s c => c = .takesPart ∧ GuaranteeScope s }

/-- On that reading čl. IV st. 1 is the special rule of the same act and prevails. It does not reach the Protocol, another act of
another rank, so `conflict` does not rest on it. -/
theorem settled_within_constitution_if_general : Settled seatRule equalityGeneral :=
  settled_specialis_within_act rfl rfl rfl ⟨fun _ _ => trivial, otherOffice, trivial, fun h => by cases h⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-! ## Controls -/

/-- Nothing collides where the exclusion is no discrimination. -/
theorem no_collision_if_not_discrimination (s : Situation) (h : ¬ discrimination.Holds s) :
    ¬ Collide protocol seatRule s :=
  fun hc => h hc.1.1.2.2

/-- Nothing collides for those the article names. -/
theorem no_collision_if_eligible (s : Situation) (he : Eligible s) : ¬ Collide protocol seatRule s := by
  intro ⟨_, _, c, _, hn⟩
  exact hn fun _ => he

/-- The Protocol if the 'pravo utvrđeno zakonom' were only the right as the election law bounds it, seats included. -/
def protocolBounded : Norm Situation Conduct :=
  { protocol with scope := fun s => GuaranteeScope s ∧ (s.office = .seat → Eligible s) }

/-- On that reading there is no conflict: those kept out would have no right to enjoy. -/
theorem no_conflict_if_law_bounds_right : ¬ GenuineConflict protocolBounded seatRule := by
  intro ⟨s, ⟨ha, hb, c, _, hn⟩, _⟩
  exact hn fun _ => ha.1.2 hb.1

end BihLaw.Findings.Bih3743CrossCheck
