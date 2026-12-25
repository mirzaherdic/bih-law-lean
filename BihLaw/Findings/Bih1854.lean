import BihLaw.Defeasible

/-!
# BIH-1854 (rejected): administrative dispute against a ruling of a parliament, a government or a council

* Zakon o upravnom postupku (ZUP; Službene novine Federacije BiH 2/98, 48/99, 61/22) čl. 222 st. 5: no appeal against rulings of the houses of the
  Parliament, the cantonal legislature, the city and municipal council, and first-instance rulings of the federal and cantonal governments; st. 6:
  'Ako protiv prvostepenih rješenja iz ovog člana žalba nije dopuštena, neposredno se može pokrenuti upravni spor kod nadležnog suda.'
* Zakon o upravnim sporovima (ZUS; 9/05) čl. 8: a dispute only against an 'upravni akt', an act by which 'nadležni organ iz člana 4.' rules on a right
  or duty in an administrative matter. Čl. 4: 'Pod pojmom organ … podrazumijevaju se organi uprave i upravne ustanove Federacije i kantona,
  gradonačelnik i općinski načelnik i gradske i općinske službe za upravu, kao i institucije koje imaju javna ovlaštenja kad u vršenju javnih
  ovlaštenja rješavaju u upravnim stvarima'.
* ZUS čl. 11 st. 1, third item: no dispute 'u stvarima o kojima neposredno, na osnovu ustavnih ovlaštenja, odlučuju domovi Parlamenta … ili
  predsjednik … odnosno zakonodavno tijelo kantona'; st. 2: in those matters 'može se voditi upravni spor kad je nadležni organ pri donošenju
  upravnog akta prekoračio granice svoje nadležnosti ili upravni akt nije donio neposredno na osnovu ustavnih ovlaštenja'.

Everything turns on whether čl. 4 is a closed list. Three readings, each a value of `covers`:

* `closed`: only the bodies čl. 4 names. Then the ZUS contradicts itself: čl. 11 st. 2 opens a dispute against acts of bodies none of which čl. 4
  names, and calls them 'nadležni organ' and their acts 'upravni akt' (`closed_contradicts_art11`).
* `byFunction`: a body acts as an 'organ' whenever it rules in an administrative matter in the exercise of public powers. **Adopted.** Nothing
  collides (`not_genuine`).
* `withArt11`: čl. 4 and the bodies of čl. 11 only. Then a genuine conflict is left for governments and councils (`genuine_if_only_art11`).

The adopted reading is an interpretation, not a proof; the other two are proved below so that a reader sees what depends on it.
-/

namespace BihLaw.Findings.Bih1854

open BihLaw

/-- Who made the act. -/
inductive Maker where
  /-- One of the bodies čl. 4 names. -/
  | namedInArt4
  | parliamentHouse
  | president
  | cantonalLegislature
  /-- City or municipal council. -/
  | council
  | federalGovernment
  | cantonalGovernment
  deriving DecidableEq, Repr

/-- An individual act. Situations left out for both laws alike: matters with another court protection, and matters for which a law expressly
excludes the dispute (ZUS čl. 11 st. 1, first and second item). -/
structure Act where
  maker : Maker
  /-- It rules on a right or duty of a person in an administrative matter ('u nekoj upravnoj stvari'). -/
  administrativeMatter : Bool
  firstInstance : Bool
  appealAllowed : Bool
  /-- Decided 'neposredno, na osnovu ustavnih ovlaštenja'. -/
  directlyOnConstitution : Bool
  /-- The body exceeded its competence (ZUS čl. 11 st. 2). -/
  exceededCompetence : Bool
  deriving DecidableEq, Repr

inductive Conduct where
  | bringDispute
  | refrain
  deriving DecidableEq, Repr

def federalLaw (act gazette article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act, gazette, article }

def zusSource (article : String) : Source :=
  federalLaw "Zakon o upravnim sporovima" "Službene novine Federacije BiH 9/05" article

/-- The bodies čl. 11 st. 1 (third item) names. -/
def namedInArt11 (m : Maker) : Prop :=
  m = .parliamentHouse ∨ m = .president ∨ m = .cantonalLegislature

def closed (m : Maker) : Prop := m = .namedInArt4
def withArt11 (m : Maker) : Prop := m = .namedInArt4 ∨ namedInArt11 m
def byFunction (_ : Maker) : Prop := True

/-- ZUS čl. 8 with čl. 4, 9 st. 2, 11 and 25 st. 1: it governs every act; a dispute may be brought only against an act of an 'organ' (`covers`) in an
administrative matter, not against a first-instance act open to appeal, and not where the body decided directly on constitutional powers unless
it exceeded its competence. In force 24. 2. 2005 (čl. 78). -/
def disputesLaw (covers : Maker → Prop) : Norm Act Conduct :=
  { source := zusSource "čl. 8 st. 1 i 2, čl. 4"
    enacted := 20050224
    scope := fun _ => True
    deontic := .duty fun s c => c = .bringDispute →
      covers s.maker ∧ s.administrativeMatter = true ∧ (s.firstInstance = true → s.appealAllowed = false) ∧
        (s.directlyOnConstitution = true → s.exceededCompetence = true) }

/-- ZUP čl. 222 st. 5 and 6 (quoted above). Conditions encoded: a body of st. 5, a first-instance ruling, no appeal, an administrative matter
decided by applying regulations (čl. 1 st. 1: 'kad u upravnim stvarima, neposredno primjenjujući propise, rješavaju'), so not directly on
constitutional powers. The law is of 1998 (2/98); its day of entry into force was not read, and only the order of the years counts here. Neither
48/99 nor 61/22 changed čl. 222. -/
def procedureLaw : Norm Act Conduct :=
  { source := federalLaw "Zakon o upravnom postupku" "Službene novine Federacije BiH 2/98, 48/99, 61/22" "čl. 222 st. 5 i 6"
    enacted := 19980101
    scope := fun s => s.maker ≠ .namedInArt4 ∧ s.maker ≠ .president ∧ s.firstInstance = true ∧ s.appealAllowed = false ∧
      s.administrativeMatter = true ∧ s.directlyOnConstitution = false
    deontic := .permission fun _ c => c = .bringDispute }

/-- ZUS čl. 11 st. 2 (quoted above), for the matters of the third item of st. 1, with čl. 9 st. 2. -/
def art11 : Norm Act Conduct :=
  { source := zusSource "čl. 11 st. 2"
    enacted := 20050224
    scope := fun s => namedInArt11 s.maker ∧ s.administrativeMatter = true ∧ (s.firstInstance = true → s.appealAllowed = false) ∧
      (s.directlyOnConstitution = false ∨ s.exceededCompetence = true)
    deontic := .permission fun _ c => c = .bringDispute }

/-- A first-instance ruling in an administrative matter, without an appeal, made by applying a law. -/
def ruling (m : Maker) : Act := ⟨m, true, true, false, false, false⟩

/-- **Why čl. 4 is not a closed list**: read so, čl. 8 forbids every dispute čl. 11 st. 2 of the same law opens. -/
theorem closed_contradicts_art11 (s : Act) (h : art11.scope s) : Collide art11 (disputesLaw closed) s := by
  refine ⟨Norm.applies_of_no_exceptions rfl h, Norm.applies_of_no_exceptions rfl trivial, .bringDispute, rfl, ?_⟩
  intro hc
  have hm : s.maker = .namedInArt4 := (hc rfl).1
  rcases h.1 with e | e | e <;> rw [hm] at e <;> cases e

/-- Read by function, čl. 4 and 8 agree with čl. 11 st. 2. -/
theorem byFunction_agrees_with_art11 (s : Act) : ¬ Collide art11 (disputesLaw byFunction) s := by
  intro ⟨ha, _, c, _, hn⟩
  obtain ⟨_, hm, hf, hk⟩ := ha.1
  refine hn fun _ => ⟨trivial, hm, hf, fun hd => ?_⟩
  rcases hk with hk | hk
  · rw [hk] at hd; cases hd
  · exact hk

/-- **BIH-1854 is no conflict** on the adopted reading: whatever ruling ZUP čl. 222 st. 5 and 6 opens to a dispute, ZUS čl. 8 opens too. -/
theorem not_genuine : ¬ GenuineConflict procedureLaw (disputesLaw byFunction) := by
  intro ⟨s, ⟨ha, _, c, _, hn⟩, _⟩
  obtain ⟨_, _, _, hap, hm, hd⟩ := ha.1
  exact hn fun _ => ⟨trivial, hm, fun _ => hap, fun h => by rw [hd] at h; cases h⟩

/-- The special rule is the earlier law's, the general rule the later law's: neither is settled, on any reading of čl. 4. -/
theorem unsettled (covers : Maker → Prop) :
    ¬ Settled procedureLaw (disputesLaw covers) ∧ ¬ Settled (disputesLaw covers) procedureLaw :=
  unsettled_specialis_posterior
    ⟨rfl, rfl, fun _ _ => trivial, ruling .namedInArt4, trivial, fun h => h.1 rfl⟩
    ⟨rfl, rfl, by simp [procedureLaw, disputesLaw, zusSource, federalLaw],
      show 0 < 19980101 by decide, show 19980101 < 20050224 by decide⟩

/-- A reading of čl. 4 that leaves out a body of ZUP čl. 222 st. 5 makes a genuine conflict for its rulings. -/
theorem genuine_if_left_out (covers : Maker → Prop) (m : Maker) (h4 : m ≠ .namedInArt4) (hp : m ≠ .president) (hm : ¬ covers m) :
    GenuineConflict procedureLaw (disputesLaw covers) :=
  ⟨ruling m,
    ⟨Norm.applies_of_no_exceptions rfl ⟨h4, hp, rfl, rfl, rfl, rfl⟩, Norm.applies_of_no_exceptions rfl trivial,
      .bringDispute, rfl, fun hc => hm (hc rfl).1⟩,
    unsettled covers⟩

/-- Reading not followed: the closed list. Witness: a municipal council's ruling. -/
theorem genuine_if_closed : GenuineConflict procedureLaw (disputesLaw closed) :=
  genuine_if_left_out closed .council (by decide) (by decide) (by simp [closed])

/-- Reading not followed: čl. 11 adds only the bodies it names. Witness: a cantonal government's ruling. -/
theorem genuine_if_only_art11 : GenuineConflict procedureLaw (disputesLaw withArt11) :=
  genuine_if_left_out withArt11 .cantonalGovernment (by decide) (by decide) (by simp [withArt11, namedInArt11])

/-! ## Cantonal laws that open the dispute (BIH-1855 to BIH-1858) -/

/-- A provision of a cantonal law that opens a dispute, without an appeal, against a decision the law has `makers` take on a founder's request.
The decision rests on that law, not directly on constitutional powers. Whether it is made in an administrative matter is left open in the scope. -/
def cantonalLaw (src : Source) (makers : Maker → Prop) : Norm Act Conduct :=
  { source := src
    scope := fun s => makers s.maker ∧ s.firstInstance = true ∧ s.appealAllowed = false ∧ s.directlyOnConstitution = false
    deontic := .permission fun _ c => c = .bringDispute }

/-- On the adopted reading, a decision in an administrative matter that the cantonal law opens to a dispute is open under the ZUS too. -/
theorem cantonal_no_collision (src : Source) (makers : Maker → Prop) (s : Act) (h : s.administrativeMatter = true) :
    ¬ Collide (cantonalLaw src makers) (disputesLaw byFunction) s := by
  intro ⟨ha, _, c, _, hn⟩
  obtain ⟨_, _, hap, hd⟩ := ha.1
  exact hn fun _ => ⟨trivial, h, fun _ => hap, fun h => by rw [hd] at h; cases h⟩

theorem cantonal_not_genuine (src : Source) (makers : Maker → Prop) (s : Act) (h : s.administrativeMatter = true) :
    ¬ GenuineConflictAt (cantonalLaw src makers) (disputesLaw byFunction) s :=
  fun hg => cantonal_no_collision src makers s h hg.1

/-- A cantonal law and the ZUS belong to different legal orders and neither yields, so any collision is genuine. -/
theorem cantonal_genuine_of (src : Source) (makers covers : Maker → Prop) (hsrc : src.jurisdiction ≠ .fbih) (s : Act)
    (h : (cantonalLaw src makers).scope s) (hn : ¬ (covers s.maker ∧ s.administrativeMatter = true)) :
    GenuineConflict (cantonalLaw src makers) (disputesLaw covers) :=
  ⟨s, ⟨Norm.applies_of_no_exceptions rfl h, Norm.applies_of_no_exceptions rfl trivial, .bringDispute, rfl,
      fun hc => hn ⟨(hc rfl).1, (hc rfl).2.1⟩⟩,
    unsettled_of_order_ne hsrc id id⟩

end BihLaw.Findings.Bih1854
