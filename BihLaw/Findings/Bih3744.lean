import BihLaw.Defeasible

/-!
# BIH-3744: president and vice-presidents of the Federation only from the three constituent peoples (Ustav Federacije BiH čl. IV.B.2 st. 1, 4, as set by Amendment CXX) vs rights enjoyed without discrimination (Protocol 12 to the European Convention čl. 1; Ustav BiH čl. II st. 4)

Formalized in MH-2474. The result rests on one open term, 'diskriminacija'.

**Amendment CXX** (Službene novine Federacije BiH 79/22), st. 1: 'Bilo koja grupa od jedanaest delegata iz svakog od klubova konstitutivnih naroda u Domu naroda može predložiti kandidata iz reda odgovarajućeg konstitutivnog naroda'. St. 2 and 3: the
same clubs with seven and four delegates. St. 4: 'Izbor za predsjednika i dva potpredsjednika … zahtijeva prihvatanje liste koju sačinjavaju tri kandidata i koja uključuje po jednog kandidata iz svakog konstitutivnog naroda'. Three candidates, one from
each of three peoples: none is left for the Others. The exceptions of st. 9, 10 and 12 change who approves the list, not who may be on it. Izborni zakon BiH čl. 9.13, 9.14 repeat the rule.

**Protocol 12**, čl. 1 st. 1: 'Uživanje svih prava utvrđenih zakonom osigurano je bez diskriminacije po bilo kojem osnovu kao što je … nacionalno ili socijalno porijeklo …'. **Ustav BiH** čl. II st. 4 secures the rights of čl. II and of the agreements
of Aneks I 'svim licima … bez diskriminacije'. The right set by law: Izborni zakon čl. 1.4 st. 1 (every citizen of age may be elected).

**Priority.** The Constitution of BiH stands above the Federation's (čl. III st. 3 b): `right_superior`. That names the norm to apply; the Federation's text stands and is applied. Unlike the Presidency of BiH (BIH-3742), no provision of the Constitution
of BiH asks for this composition, so the doubt about a special rule of the same act does not arise.

**Open term.** Whether the difference is 'diskriminacija' depends on an objective and reasonable justification. The Constitutional Court of BiH has answered for the earlier text of the same rule (U 14/12, 26 March 2015, §§ 71, 72, 77, read in MH-2474):
the then čl. IV.B.1 and IV.B.2 of the Federation's Constitution and čl. 9.13, 9.14 and 9.16 of the election law are contrary to čl. II st. 4 and to Protocol 12 čl. 1, because they keep out the Others. § 48: the seats laid down for the State's own bodies are no general model for the entities, whose bodies must meet čl. II st. 4. It did not annul them (§ 74), four of nine judges
dissenting. Amendment CXX rewrote čl. IV.B.2 in 2022 and kept 'iz svakog konstitutivnog naroda'; the preamble of that decision says that U 14/12 is still not carried out. The judgment supports the hypothesis and does not replace it.
-/

namespace BihLaw.Findings.Bih3744

/-- How the person declares. `others` includes whoever declares nothing. -/
inductive Affiliation where
  | bosniak
  | croat
  | serb
  | others
  deriving Repr, DecidableEq

/-- Someone who wants to be president or vice-president of the Federation. -/
structure Candidate where
  affiliation : Affiliation
  /-- citizen of BiH, at least 18 (Izborni zakon čl. 1.4 st. 1) -/
  citizenOfAge : Bool
  /-- every other condition is met: support among the delegates, no third term in a row (st. 14) -/
  otherwiseEligible : Bool
  deriving Repr, DecidableEq

/-- Whether the person is put on a list and holds one of the three offices if it is elected. -/
abbrev Stands := Bool

def amendmentSource : Source :=
  { jurisdiction := .fbih, rank := .constitution, act := "Odluka kojom se donose amandmani na Ustav Federacije Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 79/22, ispravka 80/22", article := "Amandman CXX (čl. IV.B.2 st. 1, 4)" }

def electionSource : Source :=
  { jurisdiction := .state, rank := .law, act := "Izborni zakon Bosne i Hercegovine",
    gazette := "Službeni glasnik BiH 23/01, 7/02, 9/02, 20/02, 25/02, 4/04, 20/04, 25/05, 52/05, 65/05, 77/05, 11/06, 24/06, 32/07, 33/08, 37/08, 32/10, 18/13, 7/14, 31/16, 41/20, 38/22, 51/22, 67/22, 24/24", article := "čl. 9.13 st. 1, čl. 9.14" }

def protocolSource : Source :=
  { jurisdiction := .state, rank := .law, act := "Protokol broj 12 uz Konvenciju za zaštitu ljudskih prava i osnovnih sloboda",
    gazette := "Službeni glasnik BiH – Međunarodni ugovori 8/03", article := "čl. 1 st. 1" }

def constitutionSource : Source :=
  { jurisdiction := .state, rank := .constitution, act := "Ustav Bosne i Hercegovine",
    gazette := "Aneks 4 Općeg okvirnog sporazuma za mir u Bosni i Hercegovini (14. 12. 1995.); Amandman I: Službeni glasnik BiH 25/09", article := "čl. II st. 4" }

/-- `Holds`: keeping this person from the three offices because of national affiliation is discrimination. -/
def discrimination : OpenTerm Candidate :=
  { term := "bez diskriminacije", source := protocolSource
    decidedBy := "the court: the Constitutional Court of BiH and the European Court of Human Rights"
    why := "the text names grounds and does not say when a difference has a sufficient reason" }

/-- Amendment CXX st. 1 to 4 (quoted above). Every candidacy for the three offices. Compliant: only a member of a constituent people is put on a list. -/
def onePerPeople : Norm Candidate Stands :=
  { source := amendmentSource
    scope := fun _ => True
    deontic := .duty fun s c => c = true → s.affiliation ≠ .others }

/-- Izborni zakon čl. 9.13 st. 1 and 9.14: the same rule in the state law. -/
def lawOnePerPeople : Norm Candidate Stands := { onePerPeople with source := electionSource }

/-- Protocol 12 čl. 1 st. 1 with Izborni zakon čl. 1.4 st. 1 (quoted above). Conditions: a citizen of age who meets every other condition, and whose exclusion would be discrimination. Ustav BiH čl. II st. 2: priority over all other law, here over the
norms of the Federation. -/
def equalRight : Norm Candidate Stands :=
  { source := protocolSource
    scope := fun s => s.citizenOfAge = true ∧ s.otherwiseEligible = true ∧ discrimination.Holds s
    outranks := fun src => src.jurisdiction = .fbih
    deontic := .permission fun _ c => c = true }

/-- Ustav BiH čl. II st. 4 (quoted above), for the same right. -/
def constitutionalRight : Norm Candidate Stands := { equalRight with source := constitutionSource, outranks := fun _ => False }

/-- A citizen of the Federation who declares as none of the three peoples. -/
def witness : Candidate := { affiliation := .others, citizenOfAge := true, otherwiseEligible := true }

theorem collides {n m : Norm Candidate Stands} (hn : n.applies witness) (hm : m.applies witness)
    (dn : n.deontic = onePerPeople.deontic) (dm : m.deontic = equalRight.deontic) : Collide n m witness := by
  refine ⟨hn, hm, ?_⟩
  rw [dn, dm]
  exact ⟨true, rfl, fun hc => hc rfl rfl⟩

/-- The witness in words: a citizen who declares as Jewish, whom delegates would support. No club may propose them and no list may contain them. If this is discrimination, the Protocol secures the right to be elected. -/
theorem conflict (h : discrimination.Holds witness) : GenuineConflict onePerPeople equalRight :=
  ⟨witness, collides (Norm.applies_of_no_exceptions rfl trivial) (Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, h⟩) rfl rfl,
    unsettled_of_order_ne (fun hj => Jurisdiction.noConfusion hj) (fun hy => hy) (fun hy => hy)⟩

/-- The same against čl. II st. 4 of the Constitution of BiH. -/
theorem conflict_constitution (h : discrimination.Holds witness) : GenuineConflict onePerPeople constitutionalRight :=
  ⟨witness, collides (Norm.applies_of_no_exceptions rfl trivial) (Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, h⟩) rfl rfl,
    unsettled_of_order_ne (fun hj => Jurisdiction.noConfusion hj) (fun hy => hy) (fun hy => hy)⟩

/-- The election law's own rule against čl. II st. 4: a law below the Constitution of BiH. -/
theorem conflict_law (h : discrimination.Holds witness) : GenuineConflict lawOnePerPeople constitutionalRight :=
  ⟨witness, collides (Norm.applies_of_no_exceptions rfl trivial) (Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, h⟩) rfl rfl,
    unsettled_of_rank_ne (fun hr => Rank.noConfusion hr) (fun hy => hy) (fun hy => hy)⟩

/-- The Constitution of BiH and the Protocol are the norms to apply. That does not cure the Federation's text. -/
theorem right_superior : PrevailsBy .superior constitutionalRight onePerPeople ∧ PrevailsBy .superior equalRight onePerPeople :=
  ⟨⟨Or.inr (Or.inl ⟨rfl, rfl, Or.inl rfl⟩), fun h => h⟩, ⟨Or.inr (Or.inr rfl), fun h => h⟩⟩

/-! ## Controls -/

/-- If the difference has a sufficient reason, so that it is no discrimination, nothing collides. -/
theorem no_collision_if_justified (s : Candidate) (h : ¬ discrimination.Holds s) : ¬ Collide onePerPeople equalRight s :=
  fun hc => h hc.2.1.1.2.2

/-- A member of a constituent people meets no clash. -/
theorem no_collision_if_constituent (s : Candidate) (h : s.affiliation ≠ .others) : ¬ Collide onePerPeople equalRight s :=
  fun ⟨_, _, _, _, hn⟩ => hn fun _ => h

end BihLaw.Findings.Bih3744
