import BihLaw.Defeasible

/-!
# BIH-1971: organs of a local community in Unsko-sanski kanton: its council and the president of the council, by law (USK čl. 48) vs set by the local community's statute (FBiH 49/06 čl. 28)

Formalized in MH-1408. Federal law: Službene novine Federacije BiH 49/06, in force on 7. 9. 2006. Cantonal law: Službeni glasnik Unsko-sanskog kantona 8/11, in force on 28. 5. 2011.

Modelling choices.
* Situation: a local community that sets its organs in its statute. Conduct: the organs the statute sets.
* Whether the cantonal list is closed does not decide the finding. On the narrower reading it names the organs every local community must have, with room for
  more; `conflict` uses only that reading. On the closed reading there is a second collision, a statute with a further organ (`conflict_closed_list`).
  BIH-1970 and BIH-1971 are decided alike.
* 49/06 čl. 28 is read as leaving the choice of the organs to the statute ('Statutom … utvrđuju se … organi'), within the municipality's statute and the founding
  act. It names no organ itself; čl. 25, 29 and 32 only suppose that there are some. If it only asked the statute to describe organs given elsewhere, nothing
  would collide (`no_collision_if_statute_only_describes`).
* USK čl. 47 st. 2 repeats the federal words. Inside the cantonal law it is read with the next article: the statute sets organs beside the two of čl. 48 and
  their work. No collision within the act is claimed.
* USK čl. 39 st. 1 gives the 'tijela upravljanja' to the municipality's statute or a decision of the council. The federal article already binds the local statute
  to the former; the witness is a municipality that left them open.
* Both are laws, of two legal orders. The cantonal law is later than 49/06, so čl. 58 st. 4 of 49/06, which ended contrary cantonal provisions on its entry into
  force, does not reach it.
-/

namespace BihLaw.Findings.Bih1971

open BihLaw

structure Community where
  /-- the municipality's statute and the founding act leave the organs to the local community's statute -/
  choiceLeft : Bool
  deriving Repr

/-- The organs the statute sets. -/
structure Organs where
  council : Bool
  presidentOfCouncil : Bool
  executiveBoard : Bool
  supervisoryBoard : Bool
  deriving DecidableEq, Repr

/-- The two organs of the cantonal list. -/
def Organs.HasListed (o : Organs) : Prop := o.council = true ∧ o.presidentOfCouncil = true

def fbih (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o principima lokalne samouprave u Federaciji Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 49/06, 51/09", article }

def canton (article : String) : Source :=
  { jurisdiction := .canton "Unsko-sanski", rank := .law, act := "Zakon o lokalnoj samoupravi Unsko-sanskog kantona",
    gazette := "Službeni glasnik Unsko-sanskog kantona 8/11", article }

/-- 49/06 čl. 28: "Statutom mjesne zajednice, u skladu sa statutom jedinice lokalne samouprave i aktom o osnivanju, utvrđuju se poslovi koje obavlja mjesna
zajednica, organi, kao i postupak izbora, organizacija i rad organa, …". There must be an organ (čl. 25: citizens decide 'putem organa mjesne zajednice'). -/
def statuteSets : Norm Community Organs :=
  { source := fbih "čl. 28"
    enacted := 20060907
    scope := fun m => m.choiceLeft = true
    deontic := .permission fun _ o =>
      o.council = true ∨ o.presidentOfCouncil = true ∨ o.executiveBoard = true ∨ o.supervisoryBoard = true }

/-- USK čl. 48: "Organi mjesne zajednice su: savjet mjesne zajednice i predsjednik savjeta mjesne zajednice." Here: at least these two. -/
def lawLists : Norm Community Organs :=
  { source := canton "čl. 48"
    enacted := 20110528
    scope := fun _ => True
    deontic := .duty fun _ o => o.HasListed }

theorem collide {m : Community} (h : m.choiceLeft = true) : Collide statuteSets lawLists m :=
  ⟨Norm.applies_of_no_exceptions rfl h, Norm.applies_of_no_exceptions rfl trivial,
    ⟨true, false, true, false⟩, Or.inl rfl, fun hc => Bool.false_ne_true hc.2⟩

def witness : Community := { choiceLeft := true }

/-- The witness in words: the municipality's statute and the founding act leave the organs open. The local community's statute sets a council (savjet) and an executive
board that represents the community, and no president of the council (savjet). The federal law leaves that to the statute; the cantonal law requires the president. -/
theorem conflict : GenuineConflict statuteSets lawLists :=
  ⟨witness, collide rfl, unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) (fun h => h) (fun h => h)⟩

/-- The closed reading: these two and no other. -/
def lawListsOnly : Norm Community Organs :=
  { lawLists with deontic := .duty fun _ o => o.HasListed ∧ o.executiveBoard = false ∧ o.supervisoryBoard = false }

/-- On the closed reading a statute that keeps both listed organs and adds a supervisory board collides too. -/
theorem conflict_closed_list : GenuineConflict statuteSets lawListsOnly :=
  ⟨witness, ⟨Norm.applies_of_no_exceptions rfl rfl, Norm.applies_of_no_exceptions rfl trivial,
      ⟨true, true, false, true⟩, Or.inl rfl, fun hc => Bool.false_ne_true hc.2.2.symm⟩,
    unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) (fun h => h) (fun h => h)⟩

/-- The reading not taken: the statute only describes the organs the law gives. -/
def statuteDescribes : Norm Community Organs := { statuteSets with deontic := .permission fun _ o => o.HasListed }

theorem no_collision_if_statute_only_describes (m : Community) : ¬ Collide statuteDescribes lawLists m :=
  fun ⟨_, _, _, hp, hn⟩ => hn hp


end BihLaw.Findings.Bih1971
