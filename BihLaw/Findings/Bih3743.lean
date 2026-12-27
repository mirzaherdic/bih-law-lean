import BihLaw.Defeasible

/-!
# BIH-3743: the House of Peoples of BiH closed to whoever is no Bosniak or Croat of the Federation and no Serb of Republika Srpska (Ustav BiH čl. IV st. 1) vs the rights set by law, enjoyed without discrimination (Protocol 12 to the European Convention čl. 1)

Formalized in MH-2474. The result rests on one open term, 'diskriminacija'.

**The rule on the seats.** Ustav BiH čl. IV st. 1: 'Dom naroda se sastoji od 15 delegata, od kojih su dvije trećine iz Federacije (uključujući pet Hrvata i pet Bošnjaka) i jedna trećina iz Republike Srpske (pet Srba).' Two thirds of fifteen are ten, all taken by the five Croats and
five Bosniaks: 'uključujući' leaves no seat (`no_seat_left`). The law repeats it (Izborni zakon čl. 9.12; čl. 9.12a on who elects them).

**Protocol 12**, čl. 1 st. 1: 'Uživanje svih prava utvrđenih zakonom osigurano je bez diskriminacije po bilo kojem osnovu kao što je … nacionalno ili socijalno porijeklo, veza sa nekom nacionalnom manjinom … ili drugi status.' St. 2: 'Nikog nijedan
organ vlasti ne smije diskriminirati ni po kojem osnovu'. The right set by law: Izborni zakon čl. 1.4 st. 1, 'Svaki državljanin Bosne i Hercegovine sa navršenih osamnaest (18) godina života ima pravo da glasa i da bude biran'. The Protocol applies
directly (Ustav BiH čl. II st. 2), so it binds the authorities that certify and elect, not only the state towards others.

**The doubt of the candidate**: whether the rule on the seats, as the special rule of the same act, limits the ban on discrimination of čl. II st. 4 of the Constitution. It does not reach the Protocol, which is another act of another rank and
states no such exception; so `conflict` is against the Protocol. The pair within the Constitution is kept apart (`Reading`): side by side the two collide (`conflict_within_constitution`), and if the rule on the seats limits čl. II st. 4 they do not
(`no_collision_if_seat_rule_limits`). The finding does not rest on that pair.

**Which of the two prevails** is disputed and does not matter here: čl. II st. 2 gives the Convention's protocols 'prioritet nad svim ostalim zakonima'; the Constitutional Court held in U 5/04 that the rights of the Convention cannot stand above the
Constitution (as its decision U 14/12, § 47, reports). Either way one text demands what the other forbids. No `outranks` is set over the Constitution.

**Open term.** Whether the difference is 'diskriminacija' depends on an objective and reasonable justification, which a court weighs. The European Court has answered (judgments read in MH-2474): Zornić v. BiH, 3681/06, §§ 30 to 32, point 3 (no affiliation
declared, Protocol 12, this House); Sejdić and Finci v. BiH [GC], 27996/06 and 34836/06, § 50, point 5 (Convention čl. 14 with Protocol 1 čl. 3). The delegates are elected indirectly; the Court applied both articles all the same.
The Constitutional Court had found the difference justified in AP 2678/06 (2006, before these judgments). The judgments support the hypothesis and do not replace it.
-/

namespace BihLaw.Findings.Bih3743

/-- How the person declares: 'konstitutivni narod' or 'grupa ostalih' (Izborni zakon čl. 4.19 st. 4). `others` includes whoever declares nothing. -/
inductive Affiliation where
  | bosniak
  | croat
  | serb
  | others
  deriving Repr, DecidableEq

inductive Entity where
  | federation
  | rs
  deriving Repr, DecidableEq

inductive Office where
  | presidency
  | houseOfPeoples
  | houseOfRepresentatives
  deriving Repr, DecidableEq

/-- Someone who wants to hold an office. -/
structure Candidate where
  affiliation : Affiliation
  /-- the entity from which the person stands -/
  entity : Entity
  office : Office
  /-- citizen of BiH, at least 18 (Izborni zakon čl. 1.4 st. 1) -/
  citizenOfAge : Bool
  /-- every other condition is met (Izborni zakon čl. 4.2; nomination under čl. 9.12c, 9.12e) -/
  otherwiseEligible : Bool
  deriving Repr, DecidableEq

/-- Whether the person stands for the office and holds it if elected. -/
abbrev Stands := Bool

/-- The seats čl. IV st. 1 provides: Bosniaks and Croats from the Federation, Serbs from Republika Srpska. -/
def Candidate.seatOpen (s : Candidate) : Bool :=
  match s.affiliation, s.entity with
  | .bosniak, .federation => true
  | .croat, .federation => true
  | .serb, .rs => true
  | _, _ => false

def constitutionSource (article : String) : Source :=
  { jurisdiction := .state, rank := .constitution, act := "Ustav Bosne i Hercegovine",
    gazette := "Aneks 4 Općeg okvirnog sporazuma za mir u Bosni i Hercegovini (14. 12. 1995.); Amandman I: Službeni glasnik BiH 25/09", article }

def protocolSource : Source :=
  { jurisdiction := .state, rank := .law, act := "Protokol broj 12 uz Konvenciju za zaštitu ljudskih prava i osnovnih sloboda",
    gazette := "Službeni glasnik BiH – Međunarodni ugovori 8/03", article := "čl. 1 st. 1" }

def electionSource : Source :=
  { jurisdiction := .state, rank := .law, act := "Izborni zakon Bosne i Hercegovine",
    gazette := "Službeni glasnik BiH 23/01, 7/02, 9/02, 20/02, 25/02, 4/04, 20/04, 25/05, 52/05, 65/05, 77/05, 11/06, 24/06, 32/07, 33/08, 37/08, 32/10, 18/13, 7/14, 31/16, 41/20, 38/22, 51/22, 67/22, 24/24", article := "čl. 9.12" }

/-- `Holds`: keeping this person from the office because of national affiliation, alone or with the entity, is discrimination. -/
def discrimination : OpenTerm Candidate :=
  { term := "bez diskriminacije", source := protocolSource
    decidedBy := "the court: the Constitutional Court of BiH and the European Court of Human Rights"
    why := "the text names grounds and does not say when a difference has a sufficient reason" }

/-- čl. IV st. 1 (quoted above). Condition: somebody stands for the House of Peoples. Compliant: only whoever a seat is open to. -/
def seatRule : Norm Candidate Stands :=
  { source := constitutionSource "čl. IV st. 1"
    scope := fun s => s.office = .houseOfPeoples
    deontic := .duty fun s c => c = true → s.seatOpen = true }

/-- Izborni zakon čl. 9.12 (quoted above): the same rule in the law. -/
def lawSeatRule : Norm Candidate Stands := { seatRule with source := electionSource }

/-- Protocol 12 čl. 1 st. 1 with Izborni zakon čl. 1.4 st. 1 (quoted above). Conditions: a citizen of age who meets every other condition, and whose exclusion would be discrimination. Allowed: to stand. -/
def equalRight : Norm Candidate Stands :=
  { source := protocolSource
    scope := fun s => s.citizenOfAge = true ∧ s.otherwiseEligible = true ∧ discrimination.Holds s
    deontic := .permission fun _ c => c = true }

/-- How čl. II st. 4 of the Constitution stands to the rule on the seats of the same act. -/
inductive Reading where
  | sideBySide
  | seatRuleLimits
  deriving Repr, DecidableEq

/-- Ustav BiH čl. II st. 4: 'Uživanje prava i sloboda, predviđenih u ovom članu ili u međunarodnim sporazumima navedenim u Aneksu I ovog Ustava, osigurano je svim licima u Bosni i Hercegovini bez diskriminacije po bilo kojem osnovu'. The
right: čl. II st. 2 with Protocol 12, and Covenant čl. 25 (Aneks I tač. 7). The exception exists only on the reading `seatRuleLimits`. -/
def constitutionalRight (r : Reading) : Norm Candidate Stands :=
  { equalRight with
    source := constitutionSource "čl. II st. 4"
    exceptions := [{ source := constitutionSource "čl. IV st. 1", holds := fun s => r = .seatRuleLimits ∧ s.office = .houseOfPeoples }] }

/-- A citizen from the Federation who declares as Roma, or as none of the three peoples. -/
def witness : Candidate := { affiliation := .others, entity := .federation, office := .houseOfPeoples, citizenOfAge := true, otherwiseEligible := true }

/-- The witness in words: a citizen from the Federation who declares as none of the three peoples wants to be a delegate, and somebody is ready to nominate them. čl. IV st. 1 has no seat for that person. If this is discrimination, the Protocol secures the right to stand. -/
theorem conflict (h : discrimination.Holds witness) : GenuineConflict seatRule equalRight :=
  ⟨witness, ⟨Norm.applies_of_no_exceptions rfl rfl, Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, h⟩, true, rfl, fun hc => absurd (hc rfl) (by decide)⟩,
    unsettled_of_rank_ne (fun hr => Rank.noConfusion hr) (fun hy => hy) (fun hy => hy)⟩

/-- A Bosniak from Republika Srpska. -/
def otherEntity : Candidate := { witness with affiliation := .bosniak, entity := .rs }

/-- The second group of the claim, members of a people in the other entity. No judgment read in MH-2474 decides this for the House of Peoples (Pilav v. BiH concerns the Presidency), so the hypothesis is weaker here than in `conflict`. -/
theorem conflict_other_entity (h : discrimination.Holds otherEntity) : GenuineConflict seatRule equalRight :=
  ⟨otherEntity, ⟨Norm.applies_of_no_exceptions rfl rfl, Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, h⟩, true, rfl, fun hc => absurd (hc rfl) (by decide)⟩,
    unsettled_of_rank_ne (fun hr => Rank.noConfusion hr) (fun hy => hy) (fun hy => hy)⟩

/-! ## The pair within the Constitution -/

theorem right_applies {s : Candidate} (h : equalRight.scope s) : (constitutionalRight .sideBySide).applies s := by
  refine ⟨h, ?_⟩
  intro e he
  simp only [constitutionalRight, List.mem_cons, List.not_mem_nil, or_false] at he
  subst he
  exact fun hr => Reading.noConfusion hr.1

/-- The same person, standing for the Presidency of BiH. -/
def elsewhere : Candidate := { witness with office := .presidency }

/-- Side by side, the two provisions of the Constitution collide too: the rule on the seats covers whoever stands, also without the right to be elected; čl. II st. 4 covers other offices. The second hypothesis is needed for that: it says that the ban on
discrimination has a case outside this office. -/
theorem conflict_within_constitution (h : discrimination.Holds witness) (he : discrimination.Holds elsewhere) :
    GenuineConflict seatRule (constitutionalRight .sideBySide) := by
  refine ⟨witness, ⟨Norm.applies_of_no_exceptions rfl rfl, right_applies ⟨rfl, rfl, h⟩, true, rfl, fun hc => absurd (hc rfl) (by decide)⟩, ?_⟩
  exact unsettled_within_act_of_incomparable rfl
    (not_moreSpecific_of (t := { witness with citizenOfAge := false }) rfl (fun hs => Bool.noConfusion hs.1))
    (not_moreSpecific_of (t := elsewhere) ⟨rfl, rfl, he⟩ (fun hs => Office.noConfusion hs))
    (fun _ hy => hy) (fun _ hy => hy) (fun _ hy => hy) (fun _ hy => hy)

/-- The law's own rule against čl. II st. 4, on the same reading: a law below the Constitution. -/
theorem conflict_law (h : discrimination.Holds witness) : GenuineConflict lawSeatRule (constitutionalRight .sideBySide) :=
  ⟨witness, ⟨Norm.applies_of_no_exceptions rfl rfl, right_applies ⟨rfl, rfl, h⟩, true, rfl, fun hc => absurd (hc rfl) (by decide)⟩,
    unsettled_of_rank_ne (fun hr => Rank.noConfusion hr) (fun hy => hy) (fun hy => hy)⟩

/-! ## Controls -/

/-- If the rule on the seats limits čl. II st. 4, nothing collides within the Constitution. -/
theorem no_collision_if_seat_rule_limits (s : Candidate) : ¬ Collide seatRule (constitutionalRight .seatRuleLimits) s :=
  fun hc => hc.2.1.2 _ (List.mem_cons_self _ _) ⟨rfl, hc.1.1⟩

/-- If the difference has a sufficient reason, so that it is no discrimination, nothing collides. -/
theorem no_collision_if_justified (s : Candidate) (h : ¬ discrimination.Holds s) : ¬ Collide seatRule equalRight s :=
  fun hc => h hc.2.1.1.2.2

/-- Whoever a seat is open to meets no clash. -/
theorem no_collision_if_seat_open (s : Candidate) (h : s.seatOpen = true) : ¬ Collide seatRule equalRight s :=
  fun ⟨_, _, _, _, hn⟩ => hn fun _ => h

/-- Fifteen delegates: ten from the Federation, of whom five Croats and five Bosniaks, and five Serbs from Republika Srpska. No seat is left. -/
theorem no_seat_left : 15 * 2 / 3 - (5 + 5) = 0 ∧ 15 / 3 - 5 = 0 := by decide

end BihLaw.Findings.Bih3743
