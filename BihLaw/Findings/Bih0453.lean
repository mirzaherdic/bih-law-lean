import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0453: the Federal Minister of Justice prescribes the form and content of an inspector's identity card (Zakon o organizaciji organa uprave čl. 120 st. 2) vs the director of the Federal Administration for Inspection Affairs does, with the Government's consent (Zakon o inspekcijama FBiH čl. 34 st. 4)

Zakon o organizaciji organa uprave u Federaciji Bosne i Hercegovine (Službene novine Federacije BiH 35/05,
as published) and Zakon o inspekcijama Federacije Bosne i Hercegovine (Službene novine Federacije BiH 73/14,
with U-1/15, 19/17, applied). Rejected candidate, proved here (MH-539).

The ZOOU gives every inspector an identity card whose form and content 'Federalni ministar pravde
propisuje' (čl. 120 st. 2). The Zakon o inspekcijama (ZI) gives the inspectors of the Federal
Administration a card and a badge whose form and content 'regulirat će se pravilnikom koji donosi direktor
Federalne uprave, uz saglasnost Vlade Federacije' (čl. 34 st. 4). For the card of a federal inspector of
the Federal Administration the two laws name different bodies to prescribe one form (`collide`).

Settled for the ZI: the ZOOU's inspection articles apply 'samo u pitanjima koja zakonom o organiziranju
tih inspekcija nisu drugačije uređena' (čl. 117), and the ZI is the law organising the federal inspections
of the Federal Administration (ZI čl. 1, 17, 25), so the ZOOU norm yields (*express*); the ZI is also the
later act (*posterior*); nothing points back (`settled`).

Modelling choices. The situation type is the identity card of an inspector of the Federal Administration.
Conduct: whose regulation fixes its form and content: the director's (`true`) or the Minister of
Justice's (`false`).
-/

namespace BihLaw.Findings.Bih0453

/-- The identity card of an inspector of the Federal Administration for Inspection Affairs. -/
structure Card where
  /-- The holder is a chief inspector ('glavni inspektor'; both articles cover every inspector). -/
  chiefInspector : Bool
  deriving Repr

def zoouSource (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law,
    act := "Zakon o organizaciji organa uprave u Federaciji Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 35/05", article }

def ziAct : String := "Zakon o inspekcijama Federacije Bosne i Hercegovine"

def ziSource (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := ziAct,
    gazette := "Službene novine Federacije BiH 73/14, 19/17 (odluka Ustavnog suda FBiH)", article }

/-- ZOOU čl. 120: "Inspektor ima iskaznicu, kojom dokazuje svoje službeno svojstvo, identitet i
ovlaštenja predviđena zakonom. Federalni ministar pravde propisuje oblik i sadržaj iskaznice, a iskaznicu
inspektoru izdaje rukovodilac organa uprave u čijoj je nadležnosti pojedina inspekcija."

Conditions encoded: an inspector's card (every `Card`). Compliant: its form is the one the Minister of
Justice prescribes. Deference, čl. 117: "… ali samo u pitanjima koja zakonom o organiziranju tih inspekcija
nisu drugačije uređena" (`yields` to the ZI). In force on 28 June 2005. -/
def ministerForm : Norm Card Bool :=
  { source := zoouSource "čl. 120 st. 2"
    enacted := 20050628
    scope := fun _ => True
    yields := fun src => src.act = ziAct
    deontic := .duty fun _ c => c = false }

/-- ZI čl. 34 st. 1 and 4: "Inspektor ima iskaznicu i značku kojom dokazuje svoje službeno svojstvo,
identitet i ovlasti propisane zakonom. … Oblik i sadržaj iskaznice i značke regulirat će se pravilnikom koji
donosi direktor Federalne uprave, uz saglasnost Vlade Federacije."

Conditions encoded: the card of an inspector of the Federal Administration (every `Card`). Compliant: its
form is the one the director's rulebook fixes. In force on 11 September 2014. -/
def directorForm : Norm Card Bool :=
  { source := ziSource "čl. 34 st. 4"
    enacted := 20140911
    scope := fun _ => True
    deontic := .duty fun _ c => c = true }

def witness : Card := { chiefInspector := false }

theorem collide : Collide ministerForm directorForm witness :=
  ⟨Norm.applies_of_no_exceptions rfl trivial, Norm.applies_of_no_exceptions rfl trivial,
    fun c ⟨h1, h2⟩ => by rw [h1] at h2; exact Bool.noConfusion h2⟩

/-- The ZOOU yields to the ZI (čl. 117), and nothing points to the ZOOU: settled for the ZI. The
rejection of BIH-0453, proved. -/
theorem settled : Settled directorForm ministerForm := by
  refine ⟨⟨.express, rfl, .inl rfl⟩, ?_⟩
  intro β hp
  cases β with
  | specialis =>
    obtain ⟨t, _, hn⟩ := hp.2.2.2
    exact hn trivial
  | posterior => exact absurd hp.2.2.2.2 (by decide)
  | superior =>
    obtain ⟨h, _⟩ := hp
    rcases h with ⟨_, h⟩ | ⟨h, _⟩ | h
    · exact absurd h (by decide)
    · exact Jurisdiction.noConfusion h
    · exact h
  | express =>
    rcases hp with h | ⟨h, _⟩
    · exact h
    · exact h

/-- *Lex posterior* points the same way. -/
theorem prevails_posterior : PrevailsBy .posterior directorForm ministerForm :=
  ⟨rfl, rfl, by decide, by decide, by decide⟩

theorem not_genuine : ∀ s, ¬ GenuineConflictAt ministerForm directorForm s :=
  fun _ => not_genuine_of_settled (.inr settled)

end BihLaw.Findings.Bih0453
