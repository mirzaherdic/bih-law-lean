import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0220 (rejected): taking land registers out of the office: allowed in a justified case with the approval of the president of the court (Pravilnik o postupanju u zemljišnoknjižnim stvarima čl. 6 st. 3) vs kept permanently in the court archive and forbidden to move elsewhere unless a law provides otherwise (FBiH ZZK čl. 27 st. 1)

Zakon o zemljišnim knjigama Federacije Bosne i Hercegovine (Službene novine Federacije BiH 19/03, 54/04, 61/22; čl. 27
as in 19/03) and Pravilnik o postupanju u zemljišnoknjižnim stvarima (Službene novine Federacije BiH 5/03, 10/07, 80/11,
6/22, 101/23; čl. 6 as in 5/03). Formalized in MH-476.

Law čl. 27 (heading 'Zemljišnoknjižni arhiv') st. 1: 'Zemljišne knjige se trajno čuvaju u arhivu suda. Zabranjeno ih je
premještati na drugo mjesto, ukoliko zakon drugačije ne propisuje.' St. 2: 'Način vođenja arhiva i uvjete koje arhiv
mora da ispuni propisuje ministar pravde.'

Rulebook čl. 6 (heading 'Čuvanje zemljišnih knjiga') st. 1: 'Zemljišne knjige se čuvaju u sigurnim prostorijama
prostorno odvojene od zbirke isprava. …' St. 3: 'Zemljišne knjige se ne smiju iznijeti iz zemljišnoknjižnog ureda, osim
u opravdanom slučaju po odobrenju predsjednika suda.'

The decision. The law's prohibition is about the place where the registers are kept, and the rulebook's permission is
about taking a volume out for a time; they govern different conduct.
* The prohibition's second sentence follows 'trajno se čuvaju u arhivu suda': what may not be moved 'na drugo mjesto'
  is the place of permanent keeping.
* The cases where the law itself 'provides otherwise' are all permanent transfers: on a change of cadastral
  municipality the office no longer competent hands 'sve dokumente' to the competent one (čl. 73 st. 2).
* The law needs volumes taken out of the archive room for a time: entries are made in them, and inspection is 'uz
  prisustvo službene osobe' (čl. 77). Read as forbidding every physical removal, čl. 27 st. 1 would forbid the work the
  law itself orders.
* The rulebook, made under čl. 27 st. 2 ('način vođenja arhiva'), uses another verb, 'iznijeti' (take out), in an
  article on keeping the registers (st. 1, 2), next to the rule that they are kept in secure rooms: a removal after
  which the volume comes back to its place.
On that reading the law forbids relocating the registers and the rulebook allows, in a justified case with the
president's approval, only a temporary removal: no conduct the rulebook allows is one the law forbids
(`not_genuine`, without any determination of 'opravdani slučaj').

Read literally, with 'premještati na drugo mjesto' covering any removal from the archive, and if the president
determines a case justified, the rulebook would allow what the law forbids, and as a bylaw against its law the conflict
would be genuine (`literal_genuine`); that reading makes čl. 27 st. 1 forbid the entries and inspections the law orders.

Modelling choices.
* Situation: a land register volume taken out of the land register office (to a cadastre office, a court expert): with
  the president's approval or not, permanently (its place of keeping changed) or for a time, and whether a law provides
  for it. 'opravdani slučaj' is an open term, decided by the president of the court.
* Conduct: the volume is taken out (true) or stays (false).
-/

namespace BihLaw.Findings.Bih0220

/-- A volume of a land register taken out of the land register office. -/
structure Removal where
  /-- The president of the court approved it ('po odobrenju predsjednika suda'). -/
  approved : Bool
  /-- The removal changes the place where the volume is kept, rather than taking it out for a time. -/
  relocates : Bool
  /-- A law provides for this removal ('ukoliko zakon drugačije ne propisuje'). -/
  lawProvides : Bool
  deriving Repr

/-- Whether the volume is taken out. -/
abbrev TakenOut := Bool

def lawSrc (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o zemljišnim knjigama Federacije Bosne i Hercegovine"
    gazette := "Službene novine Federacije BiH 19/03, 54/04, 61/22", article }

def rulebookSrc (article : String) : Source :=
  { jurisdiction := .fbih, rank := .bylaw, act := "Pravilnik o postupanju u zemljišnoknjižnim stvarima"
    gazette := "Službene novine Federacije BiH 5/03, 10/07, 80/11, 6/22, 101/23", article }

/-- 'opravdani slučaj' (rulebook čl. 6 st. 3). -/
def justifiedCase : OpenTerm Removal :=
  { term := "u opravdanom slučaju"
    source := rulebookSrc "čl. 6 st. 3"
    decidedBy := "the president of the court, who approves the removal"
    why := "the rulebook gives no criteria for a justified case" }

/-- "… ukoliko zakon drugačije ne propisuje": a law providing for the removal. -/
def lawOtherwise : Exception Removal :=
  { source := lawSrc "čl. 27 st. 1", holds := fun r => r.lawProvides = true }

/-- Law čl. 27 st. 1: "Zemljišne knjige se trajno čuvaju u arhivu suda. Zabranjeno ih je premještati na drugo mjesto,
ukoliko zakon drugačije ne propisuje."

Condition encoded (the decision's reading): the removal changes the place where the registers are kept. Exception: a
law provides otherwise; the clause yields to a law, so `yields` holds for sources of rank law. Compliant: not taking the
volume out. -/
def art27 : Norm Removal TakenOut :=
  { source := lawSrc "čl. 27 st. 1"
    scope := fun r => r.relocates = true
    exceptions := [lawOtherwise]
    yields := fun s => s.rank = .law
    deontic := .duty fun _ c => c = false }

/-- Rulebook čl. 6 st. 3: "Zemljišne knjige se ne smiju iznijeti iz zemljišnoknjižnog ureda, osim u opravdanom slučaju po
odobrenju predsjednika suda."

Conditions encoded (the decision's reading of 'iznijeti'): a removal for a time, in a justified case, with the
president's approval. Allows: taking the volume out. -/
def art6 : Norm Removal TakenOut :=
  { source := rulebookSrc "čl. 6 st. 3"
    scope := fun r => r.relocates = false ∧ justifiedCase.Holds r ∧ r.approved = true
    deontic := .permission fun _ c => c = true }

/-- The law's prohibition and the rulebook's permission never govern the same removal, so they never collide; no
determination of 'opravdani slučaj' is needed. The rejection names this theorem. -/
theorem not_genuine : ∀ r, ¬ GenuineConflictAt art6 art27 r := by
  intro r ⟨⟨h6, h27, _⟩, _⟩
  have h1 : r.relocates = false := h6.1.1
  have h2 : r.relocates = true := h27.1
  rw [h1] at h2
  exact Bool.noConfusion h2

/-! ### The literal reading -/

/-- Law čl. 27 st. 1 read as forbidding every removal from the archive, permanent or not. -/
def art27Literal : Norm Removal TakenOut :=
  { source := lawSrc "čl. 27 st. 1"
    scope := fun _ => True
    exceptions := [lawOtherwise]
    yields := fun s => s.rank = .law
    deontic := .duty fun _ c => c = false }

/-- Rulebook čl. 6 st. 3 read as allowing any removal in a justified case with approval. -/
def art6Literal : Norm Removal TakenOut :=
  { source := rulebookSrc "čl. 6 st. 3"
    scope := fun r => justifiedCase.Holds r ∧ r.approved = true
    deontic := .permission fun _ c => c = true }

/-- Witness: the president approves, as a justified case, sending a volume to a court expert examining an entry said
to be forged, for a time; no law provides for it. -/
def witness : Removal := { approved := true, relocates := false, lawProvides := false }

/-- On the literal reading, if the president determines the case justified, the rulebook allows what the law forbids;
a bylaw against its law is a genuine conflict (`superior` names the law but settles nothing). The rejection rests on
reading 'premještati na drugo mjesto' as relocating the place of keeping. -/
theorem literal_genuine (hj : Determined [justifiedCase] witness) : GenuineConflict art6Literal art27Literal :=
  ⟨witness,
    ⟨⟨⟨hj justifiedCase (List.mem_singleton.mpr rfl), rfl⟩, fun _ he => by cases he⟩,
      ⟨trivial, fun e he => by
        simp only [art27Literal, List.mem_cons, List.mem_nil_iff, or_false] at he
        subst he
        simp [lawOtherwise, witness]⟩,
      ⟨true, rfl, Bool.noConfusion⟩⟩,
    unsettled_of_rank_ne (by decide) (fun h => h) (fun h => Rank.noConfusion h)⟩

end BihLaw.Findings.Bih0220
