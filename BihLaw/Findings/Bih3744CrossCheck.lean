import BihLaw.Defeasible

/-!
# BIH-3744, cross-check (MH-2557)

Who may be president or vice-president of the Federation. Formalized from the articles only, before the first module was
opened.

* Ustav Federacije BiH čl. IV.B.2 as set by Amendment CXX, st. 1: 'Bilo koja grupa od jedanaest delegata iz svakog od
  klubova konstitutivnih naroda u Domu naroda može predložiti kandidata iz reda odgovarajućeg konstitutivnog naroda, …';
  st. 4: 'Izbor … zahtijeva prihvatanje liste koju sačinjavaju tri kandidata i koja uključuje po jednog kandidata iz
  svakog konstitutivnog naroda predloženog u odgovarajućem klubu konstitutivnog naroda'. St. 2 and 3 lower the number of
  delegates, not the clubs; st. 9 to 12 excuse a chamber's vote, not the composition. The constituent peoples are
  'Bošnjaci, Hrvati i Srbi' (čl. I.1 st. 2). Three places, one for each: none is left for the Others.
* Izborni zakon BiH čl. 9.13 st. 1 and 9.14 repeat it.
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

Reading. A list of three with one candidate from each constituent people leaves out every other person: st. 1 speaks of
a power ('može predložiti'), but there is no other way to become a candidate. Whether that is discrimination is an open
term.
-/

namespace BihLaw.Findings.Bih3744CrossCheck

open BihLaw

/-- The declared people; `other` is a member of the Others or of a national minority, or a person who declares as none
of the three. -/
inductive People where
  | bosniak
  | croat
  | serb
  | other
  deriving DecidableEq

structure Situation where
  people : People
  /-- Every condition other than national origin is met: a citizen of eighteen on the voters' register (Izborni zakon
  čl. 1.4), under none of the bans of its čl. 1.6 to 1.8 or of Ustav FBiH čl. IX.4 st. 3, not after two elections in a row
  (Amendment CXX st. 14), and delegates of the House of Peoples ready to propose the person. -/
  otherConditionsMet : Bool

/-- `candidate`: the person is proposed and put on the list for president and vice-presidents. -/
inductive Conduct where
  | candidate
  | notCandidate
  deriving DecidableEq

def Constituent (s : Situation) : Prop := s.people ≠ .other

instance (s : Situation) : Decidable (Constituent s) := by unfold Constituent; infer_instance

def amendmentSource : Source where
  jurisdiction := .fbih
  rank := .constitution
  act := "Odluka kojom se donose amandmani na Ustav Federacije Bosne i Hercegovine"
  gazette := "Službene novine Federacije BiH 79/22 (5. 10. 2022), ispravka 80/22 (7. 10. 2022)"
  article := "Amandman CXX (čl. IV.B.2 st. 1, 4)"

def equalitySource : Source where
  jurisdiction := .state
  rank := .constitution
  act := "Ustav Bosne i Hercegovine"
  gazette := "Aneks 4 Općeg okvirnog sporazuma za mir u Bosni i Hercegovini (14. 12. 1995.); Amandman I: Službeni glasnik BiH 25/09"
  article := "čl. II st. 4"

def protocolSource : Source where
  jurisdiction := .state
  rank := .law
  act := "Protokol broj 12 uz Konvenciju za zaštitu ljudskih prava i osnovnih sloboda"
  gazette := "Službeni glasnik BiH – Međunarodni ugovori 8/03"
  article := "čl. 1 st. 1"

def electionLawSource : Source where
  jurisdiction := .state
  rank := .law
  act := "Izborni zakon Bosne i Hercegovine"
  gazette := "Službeni glasnik BiH 23/01, 7/02, 9/02, 20/02, 25/02, 4/04, 20/04, 25/05, 52/05, 65/05, 77/05, 11/06, 24/06, 32/07, 33/08, 37/08, 32/10, 18/13, 7/14, 31/16, 41/20, 38/22, 51/22, 67/22, 24/24"
  article := "čl. 9.13 st. 1"

/-- 'Bez diskriminacije': whether the difference in treatment has no sufficient reason. The texts do not say when it
has one (the Protocol's preamble only speaks of a 'cilj i razumno opravdanje'), so a court decides. -/
def discrimination : OpenTerm Situation where
  term := "bez diskriminacije"
  source := protocolSource
  decidedBy := "the courts: the Constitutional Court of BiH and the European Court of Human Rights"
  why := "neither text says when a difference by national origin has an objective and reasonable justification"

/-- The person meets the other conditions, is kept out by national origin alone, and that is discrimination. -/
def GuaranteeScope (s : Situation) : Prop :=
  s.otherConditionsMet = true ∧ ¬ Constituent s ∧ discrimination.Holds s

/-- Ustav BiH čl. II st. 4 with Aneks I tač. 7 (Covenant čl. 25). Its priority over the entity's constitution (čl. III
st. 3 b) is built into the framework. -/
def equality : Norm Situation Conduct where
  source := equalitySource
  scope := GuaranteeScope
  deontic := .permission fun _ c => c = .candidate

/-- Protocol 12 čl. 1 st. 1, applied directly (Ustav BiH čl. II st. 2: 'prioritet nad svim ostalim zakonima'; čl. III
st. 3 b binds the entities to it through the Constitution). `outranks` is limited to laws, as the words are. -/
def protocol : Norm Situation Conduct where
  source := protocolSource
  scope := GuaranteeScope
  outranks src := src.rank = .law
  deontic := .permission fun _ c => c = .candidate

/-- Amendment CXX, čl. IV.B.2 st. 1 and 4: for everyone, a candidate is one from a constituent people. No exception. -/
def amendment : Norm Situation Conduct where
  source := amendmentSource
  scope _ := True
  deontic := .duty fun s c => c = .candidate → Constituent s

/-- Izborni zakon čl. 9.13 st. 1: the same rule. -/
def electionLaw : Norm Situation Conduct :=
  { amendment with source := electionLawSource }

/-- One of the Others who meets every other condition. -/
def witness : Situation := ⟨.other, true⟩

theorem collide_of {a b : Norm Situation Conduct} {s : Situation}
    (ha : a.applies s) (hb : b.applies s) (hda : a.deontic = equality.deontic)
    (hdb : b.deontic = amendment.deontic) (he : ¬ Constituent s) : Collide a b s := by
  refine ⟨ha, hb, ?_⟩
  rw [hda, hdb]
  exact ⟨.candidate, rfl, fun h => he (h rfl)⟩

theorem guarantee_witness (h : Determined [discrimination] witness) : GuaranteeScope witness :=
  ⟨rfl, by decide, h _ (List.mem_singleton.2 rfl)⟩

/-- **The conflict**, if excluding the witness is discrimination. Witness: one of the Others who meets every other
condition and whom delegates would propose. The Constitution of BiH lets the person be a candidate, the Constitution of
the Federation keeps them out. Two legal orders, neither norm yielding: nothing settles the pair. -/
theorem conflict (h : Determined [discrimination] witness) : GenuineConflict equality amendment :=
  ⟨witness, collide_of (Norm.applies_of_no_exceptions rfl (guarantee_witness h))
      (Norm.applies_of_no_exceptions rfl trivial) rfl rfl (by decide),
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- The same against Protocol 12. -/
theorem conflict_protocol (h : Determined [discrimination] witness) : GenuineConflict protocol amendment :=
  ⟨witness, collide_of (Norm.applies_of_no_exceptions rfl (guarantee_witness h))
      (Norm.applies_of_no_exceptions rfl trivial) rfl rfl (by decide),
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- The same against the election law, whose rank is below the Constitution of BiH. -/
theorem conflict_election_law (h : Determined [discrimination] witness) : GenuineConflict equality electionLaw :=
  ⟨witness, collide_of (Norm.applies_of_no_exceptions rfl (guarantee_witness h))
      (Norm.applies_of_no_exceptions rfl trivial) rfl rfl (by decide),
    unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)⟩

/-- Which norm to apply: the Constitution of BiH (čl. III st. 3 b). That makes the amendment's rule unlawful there and
does not reconcile the two. -/
theorem state_constitution_prevails (h : Determined [discrimination] witness) :
    PrevailsBy .superior equality amendment ∧ equality.applies witness :=
  ⟨⟨Or.inr (Or.inl ⟨rfl, rfl, Or.inl rfl⟩), fun h => h⟩,
    Norm.applies_of_no_exceptions rfl (guarantee_witness h)⟩

/-! ## Controls -/

/-- Nothing collides where the exclusion is no discrimination. -/
theorem no_collision_if_not_discrimination (s : Situation) (h : ¬ discrimination.Holds s) :
    ¬ Collide equality amendment s ∧ ¬ Collide protocol amendment s :=
  ⟨fun hc => h hc.1.1.2.2, fun hc => h hc.1.1.2.2⟩

/-- Nothing collides for a Bosniak, a Croat or a Serb. -/
theorem no_collision_if_constituent (s : Situation) (hs : Constituent s) :
    ¬ Collide equality amendment s ∧ ¬ Collide protocol amendment s :=
  ⟨fun hc => hc.1.1.2.1 hs, fun hc => hc.1.1.2.1 hs⟩

end BihLaw.Findings.Bih3744CrossCheck
