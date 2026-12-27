import BihLaw.Defeasible

/-!
# BIH-3522 (rejected): administrative dispute against a first-instance ruling of the Mayor or the Government of Brčko District

* Zakon o upravnom postupku Brčko distrikta BiH (ZUP; 3/00 to 23/19) čl. 209 st. 1: 'Ako protiv prvostepenog rješenja iz člana 208 ovog zakona nije dozvoljena žalba, neposredno se
  može pokrenuti upravni spor.' St. 3: no appeal against first-instance acts of the Assembly, the Government and the Mayor.
* Zakon o upravnim sporovima Brčko Distrikta BiH (ZUS; 4/00, 1/01) čl. 6: a dispute only against an 'upravni akt', an act by which 'organ iz člana 4' rules on a right or duty in an
  administrative matter. Čl. 4: 'Pod organom … podrazumijevaju se Odjeli, pravna i druga lica koja imaju javna ovlaštenja iz člana 1 ovog Zakona.' Čl. 1 names the departments and
  'preduzeća, ustanove i druga pravna lica koja imaju javna ovlaštenja'.

Rejected in MH-2431. Everything turns on whether čl. 4 is a closed list, as in BIH-1854 (FBiH). Three readings, each a value of `covers`:

* `closed`: only the departments and the legal persons of čl. 1. Then the ZUS contradicts itself. Čl. 7 st. 1 opens the dispute against an act 'koji je donesen u drugom stepenu',
  and čl. 19 st. 1 names who decides in the second instance: the Appeals Commission, as does ZUP čl. 11 st. 1. The Commission is neither a department nor a legal person
  with public powers. Read as closed, čl. 6 would forbid the ordinary administrative dispute (`closed_contradicts_art7`).
* `byFunction`: whoever rules in an administrative matter in the exercise of public powers ('druga lica koja imaju javna ovlaštenja'). **Adopted.** Nothing collides (`not_genuine`).
  Čl. 9 st. 1 item 3 agrees: it takes out what the Assembly decides directly on statutory powers, needless if only departments and legal persons counted. It does not
  name the Mayor or the Government.
* `withCommission`: čl. 4 and the Commission only. Then a genuine conflict is left for the Mayor (`genuine_if_only_commission`).

**Against the adopted reading:** čl. 1 and 4 do not name the Mayor, and čl. 36, 47 and 48 have the court turn to the Mayor to see its judgments carried out by the 'nadležni organ', as someone
apart from it. It is an interpretation, not a proof; the other two are proved below so that a reader sees what depends on it.

**The Government** was added to ZUP čl. 209 st. 3 by 19/07 (čl. 3), in force 17. 7. 2007 (ZUP čl. 287). For it the special rule is also the later one, so the pair is
settled on every reading (`government_settled`).
-/

namespace BihLaw.Findings.Bih3522

open BihLaw

/-- Who made the act. -/
inductive Maker where
  | department
  /-- an enterprise, institution or other legal person with public powers (ZUS čl. 1) -/
  | legalPerson
  | appealsCommission
  | mayor
  | government
  deriving DecidableEq, Repr

/-- An individual act. Situations left out for both laws alike: matters with another court protection and matters for which a law expressly excludes the dispute (ZUS čl. 9 st. 1,
items 1 and 2), and the Assembly (item 3). -/
structure Act where
  maker : Maker
  /-- It rules on a right or duty of a person in an administrative matter ('u nekoj upravnoj stvari'). -/
  administrativeMatter : Bool
  firstInstance : Bool
  appealAllowed : Bool
  deriving DecidableEq, Repr

inductive Conduct where
  | bringDispute
  | refrain
  deriving DecidableEq, Repr

def zusSource (article : String) : Source :=
  { jurisdiction := .brcko, rank := .law, act := "Zakon o upravnim sporovima Brčko Distrikta Bosne i Hercegovine",
    gazette := "Službeni glasnik Brčko Distrikta BiH 4/00, 1/01", article }

def closed (m : Maker) : Prop := m = .department ∨ m = .legalPerson
def withCommission (m : Maker) : Prop := closed m ∨ m = .appealsCommission
def byFunction (_ : Maker) : Prop := True

/-- ZUS čl. 6 with čl. 4, 7 and 23 st. 1: it governs every act; a dispute may be brought only against an act of an 'organ' (`covers`) in an administrative matter, and not against a
first-instance act open to appeal. Applied from 1. 4. 2001 (čl. 52 st. 1). -/
def disputesLaw (covers : Maker → Prop) : Norm Act Conduct :=
  { source := zusSource "čl. 6, čl. 4"
    enacted := 20010401
    scope := fun _ => True
    deontic := .duty fun s c => c = .bringDispute →
      covers s.maker ∧ s.administrativeMatter = true ∧ (s.firstInstance = true → s.appealAllowed = false) }

/-- ZUP čl. 209 st. 1 with st. 3 (quoted above), for the body `m` of st. 3, whose rule is of `date`. Conditions encoded: a first-instance ruling of that body, no appeal, an
administrative matter (čl. 1, 1a). -/
def procedureLaw (m : Maker) (date : Nat) : Norm Act Conduct :=
  { source :=
      { jurisdiction := .brcko, rank := .law, act := "Zakon o upravnom postupku Brčko distrikta Bosne i Hercegovine",
        gazette :=
          "Službeni glasnik Brčko distrikta BiH 3/00, 5/00, 9/02, 8/04, 25/05, 8/07, 10/07, 19/07, 2/08, 36/09, 48/11 (prečišćeni tekst), 21/18, 23/19",
        article := "čl. 209 st. 1 i 3" }
    enacted := date
    scope := fun s => s.maker = m ∧ s.firstInstance = true ∧ s.appealAllowed = false ∧ s.administrativeMatter = true
    deontic := .permission fun _ c => c = .bringDispute }

/-- The Mayor stands in čl. 209 st. 3 since 3/00 (original read in MH-2431), in force 5. 9. 2000. -/
def mayorRule : Norm Act Conduct := procedureLaw .mayor 20000905

/-- The Government stands there since 19/07, in force 17. 7. 2007. -/
def governmentRule : Norm Act Conduct := procedureLaw .government 20070717

/-- ZUS čl. 7 st. 1: 'Upravni spor može se pokrenuti protiv upravnog akta koji je donesen u drugom stepenu', by the Appeals Commission (čl. 19 st. 1). -/
def art7 : Norm Act Conduct :=
  { source := zusSource "čl. 7 st. 1"
    enacted := 20010401
    scope := fun s => s.maker = .appealsCommission ∧ s.firstInstance = false ∧ s.administrativeMatter = true
    deontic := .permission fun _ c => c = .bringDispute }

/-- **Why čl. 4 is not a closed list**: read so, čl. 6 forbids every dispute čl. 7 st. 1 of the same law opens against a decision on an appeal. -/
theorem closed_contradicts_art7 (s : Act) (h : art7.scope s) : Collide art7 (disputesLaw closed) s := by
  refine ⟨Norm.applies_of_no_exceptions rfl h, Norm.applies_of_no_exceptions rfl trivial, .bringDispute, rfl, ?_⟩
  intro hc
  have hm : s.maker = .appealsCommission := h.1
  rcases (hc rfl).1 with e | e <;> rw [hm] at e <;> cases e

/-- Read by function, čl. 4 and 6 agree with čl. 7 st. 1. -/
theorem byFunction_agrees_with_art7 (s : Act) : ¬ Collide art7 (disputesLaw byFunction) s := by
  intro ⟨ha, _, c, _, hn⟩
  obtain ⟨_, hf, hm⟩ := ha.1
  exact hn fun _ => ⟨trivial, hm, fun h => by rw [hf] at h; cases h⟩

/-- On the adopted reading, whatever ruling ZUP čl. 209 opens to a dispute, the ZUS opens too. -/
theorem no_collision (m : Maker) (date : Nat) (s : Act) : ¬ Collide (procedureLaw m date) (disputesLaw byFunction) s := by
  intro ⟨ha, _, c, _, hn⟩
  obtain ⟨_, _, hap, hm⟩ := ha.1
  exact hn fun _ => ⟨trivial, hm, fun _ => hap⟩

/-- **BIH-3522 is no conflict** on the adopted reading, for the Mayor or the Government. -/
theorem not_genuine : ¬ GenuineConflict mayorRule (disputesLaw byFunction) ∧ ¬ GenuineConflict governmentRule (disputesLaw byFunction) :=
  ⟨fun ⟨s, h, _⟩ => no_collision _ _ s h, fun ⟨s, h, _⟩ => no_collision _ _ s h⟩

/-- A first-instance ruling in an administrative matter, without an appeal. -/
def ruling (m : Maker) : Act := ⟨m, true, true, false⟩

theorem more_specific (m : Maker) (hm : m ≠ .department) (date : Nat) (covers : Maker → Prop) :
    MoreSpecific (procedureLaw m date) (disputesLaw covers) :=
  ⟨fun _ _ => trivial, ruling .department, trivial, fun h => hm (Eq.symm h.1)⟩

/-- A reading of čl. 4 that leaves out the Mayor makes a genuine conflict: the special rule is the earlier law's, the general one the later law's. -/
theorem genuine_if_left_out (covers : Maker → Prop) (h : ¬ covers .mayor) : GenuineConflict mayorRule (disputesLaw covers) :=
  ⟨ruling .mayor,
    ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl, rfl⟩, Norm.applies_of_no_exceptions rfl trivial, .bringDispute, rfl, fun hc => h (hc rfl).1⟩,
    unsettled_specialis_posterior ⟨rfl, rfl, more_specific .mayor (by decide) _ covers⟩
      ⟨rfl, rfl, by simp [mayorRule, procedureLaw, disputesLaw, zusSource], show 0 < 20000905 by decide, show 20000905 < 20010401 by decide⟩⟩

/-- Reading not followed: the closed list. -/
theorem genuine_if_closed : GenuineConflict mayorRule (disputesLaw closed) :=
  genuine_if_left_out closed (by simp [closed])

/-- Reading not followed: only the Commission is added. -/
theorem genuine_if_only_commission : GenuineConflict mayorRule (disputesLaw withCommission) :=
  genuine_if_left_out withCommission (by simp [withCommission, closed])

/-- For the Government the procedure law's rule is special and later: settled, whatever čl. 4 covers. -/
theorem government_settled (covers : Maker → Prop) : Settled governmentRule (disputesLaw covers) := by
  refine ⟨⟨.specialis, rfl, rfl, rfl, more_specific .government (by decide) _ covers⟩, ?_⟩
  intro β hp
  cases β with
  | specialis => exact hp.2.2.2.elim fun t ⟨_, h⟩ => h trivial
  | posterior => exact absurd hp.2.2.2.2 (show ¬ 20070717 < 20010401 by decide)
  | superior =>
    rcases hp.1 with ⟨_, h⟩ | ⟨h, _⟩ | h
    · exact absurd h (by simp [Rank.Above, governmentRule, procedureLaw, disputesLaw, zusSource])
    · cases h
    · exact h
  | express =>
    rcases hp with h | h
    · exact h
    · exact h.1

end BihLaw.Findings.Bih3522
