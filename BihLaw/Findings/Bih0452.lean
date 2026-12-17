import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0452: an inspector must carry out the inspection on every request of a natural or legal person (Zakon o organizaciji organa uprave čl. 121 st. 2–3) vs the inspector inspects on a request to protect the applicant's rights 'ako ocijeni opravdanim' (Zakon o inspekcijama FBiH čl. 86 st. 1)

Zakon o organizaciji organa uprave u Federaciji Bosne i Hercegovine (Službene novine Federacije BiH 35/05,
as published) and Zakon o inspekcijama Federacije Bosne i Hercegovine (Službene novine Federacije BiH 73/14,
with U-1/15, 19/17, applied). Rejected candidate, proved here (MH-539).

The ZOOU lets every natural and legal person ask an inspector to carry out an inspection and obliges the
inspector to do so: 'Po zahtjevu, odnosno inicijativi iz stava 2. ovog člana inspektor je obavezan izvršiti
inspekcijski nadzor' (čl. 121 st. 3). The Zakon o inspekcijama (ZI) makes the inspection on a request of a
person who seeks it to protect his own rights or legal interests depend on the inspector's assessment:
'Inspektor, ako ocijeni opravdanim, izvršit će inspekcijski nadzor' (čl. 86 st. 1). Read a contrario, the
ZI allows the inspector not to inspect where he does not judge the request justified, which the ZOOU
forbids (`collide`, on the hypothesis that the inspector so judges: 'ako ocijeni opravdanim' is an open
term, `justified`).

The collision is settled for the ZI: the ZOOU's inspection articles apply 'samo u pitanjima koja zakonom o
organiziranju tih inspekcija nisu drugačije uređena' (čl. 117), and the ZI is the law that organises the
federal inspections of the Federal Administration for Inspection Affairs (ZI čl. 1, 17, 25), so the ZOOU
norm yields to it (*express*); the ZI is also the later act (*posterior*) and its norm the narrower one
(*specialis*); nothing points back (`settled`). The ZI's repeal of federal laws 'u dijelu koji regulira
jedinstveni postupak i procesne radnje inspekcijskog nadzora' (čl. 178 st. 3) points the same way.

Modelling choices. The situation type is a written or oral request to a federal inspector of the Federal
Administration to carry out an inspection. Conduct: whether the inspector carries it out.
-/

namespace BihLaw.Findings.Bih0452

/-- A request to a federal inspector of the Federal Administration to carry out an inspection. -/
structure Request where
  /-- The applicant seeks the inspection to protect his own rights or legal interests ('radi zaštite
  svojih prava ili pravnih interesa', ZI čl. 86 st. 1). -/
  ownRights : Bool
  deriving Repr

def zoouSource (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law,
    act := "Zakon o organizaciji organa uprave u Federaciji Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 35/05", article }

def ziAct : String := "Zakon o inspekcijama Federacije Bosne i Hercegovine"

def ziSource (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := ziAct,
    gazette := "Službene novine Federacije BiH 73/14, 19/17 (odluka Ustavnog suda FBiH)", article }

/-- 'ako ocijeni opravdanim' (ZI čl. 86 st. 1): whether the inspection on the request is justified. -/
def justified : OpenTerm Request :=
  { term := "ako ocijeni opravdanim"
    source := ziSource "čl. 86 st. 1"
    decidedBy := "the inspector to whom the request is made, under review on appeal and in an administrative dispute"
    why := "the law gives no criteria for when an inspection on a person's request is justified" }

/-- ZOOU čl. 121 st. 2–3: "Svako fizičko i pravno lice ima pravo podnijeti zahtjev, ili inicijativu
inspektoru da izvrši određeni inspekcijski nadzor i preduzme upravne mjere za koje je ovlašteno zakonom.
Po zahtjevu, odnosno inicijativi iz stava 2. ovog člana inspektor je obavezan izvršiti inspekcijski nadzor
i preduzeti odgovarajuće mjere i o tome pisano obavijestiti podnosioca zahtjeva, odnosno inicijative u roku
od 15 dana od dana prijema zahtjeva ili inicijative."

Conditions encoded: a request of a natural or legal person (every `Request`). Compliant: the inspector
inspects. Deference, čl. 117: "Odredbe čl. od 118. do 134. ovog Zakona primjenjuju se na inspekcije koje su
organizirane u organima uprave, kao i na inspekcije organizirane u okviru posebnih uprava za inspekcije, ali
samo u pitanjima koja zakonom o organiziranju tih inspekcija nisu drugačije uređena." (`yields` to the ZI,
the law organising the federal inspections of the Federal Administration). In force on 28 June 2005. -/
def mustInspect : Norm Request Bool :=
  { source := zoouSource "čl. 121 st. 3"
    enacted := 20050628
    scope := fun _ => True
    yields := fun src => src.act = ziAct
    deontic := .duty fun _ c => c = true }

/-- ZI čl. 86 st. 1, read a contrario: "Inspektor, ako ocijeni opravdanim, izvršit će inspekcijski nadzor
na pisani ili usmeni zahtjev pravnog i fizičkog lica koje radi zaštite svojih prava ili pravnih interesa
traži da se izvrši inspekcijski nadzor."

Conditions encoded: a request to protect the applicant's own rights or legal interests, and the inspector
does not judge the inspection justified. Allowed: not inspecting. In force on 11 September 2014. -/
def mayDecline : Norm Request Bool :=
  { source := ziSource "čl. 86 st. 1 (a contrario)"
    enacted := 20140911
    scope := fun s => s.ownRights = true ∧ ¬ justified.Holds s
    deontic := .permission fun _ c => c = false }

/-- A company asks a federal labour inspector to inspect its competitor to protect its own interests. -/
def witness : Request := { ownRights := true }

/-- A request made in the public interest, not to protect the applicant's rights. -/
def publicRequest : Request := { ownRights := false }

/-- If the inspector does not judge the inspection justified, the ZOOU obliges him to inspect and the ZI
(a contrario) allows him not to. -/
theorem collide (h : ¬ justified.Holds witness) : Collide mustInspect mayDecline witness :=
  ⟨Norm.applies_of_no_exceptions rfl trivial, Norm.applies_of_no_exceptions rfl ⟨rfl, h⟩,
    false, rfl, fun h => Bool.noConfusion h⟩

/-- ZI čl. 86 st. 1 is strictly narrower. -/
theorem more_specific : MoreSpecific mayDecline mustInspect :=
  ⟨fun _ _ => trivial, ⟨publicRequest, trivial, fun h => Bool.noConfusion h.1⟩⟩

/-- The ZOOU yields to the ZI (čl. 117), and nothing points to the ZOOU: the collision is settled for the
ZI. The rejection of BIH-0452, proved. -/
theorem settled : Settled mayDecline mustInspect := by
  refine ⟨⟨.express, rfl, .inl rfl⟩, ?_⟩
  intro β hp
  cases β with
  | specialis =>
    have h := hp.2.2.1 publicRequest trivial
    exact Bool.noConfusion h.1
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

/-- *Lex posterior* and *lex specialis* point the same way. -/
theorem prevails_posterior : PrevailsBy .posterior mayDecline mustInspect :=
  ⟨rfl, rfl, by decide, by decide, by decide⟩

theorem prevails_specialis : PrevailsBy .specialis mayDecline mustInspect :=
  ⟨rfl, rfl, more_specific⟩

theorem not_genuine : ∀ s, ¬ GenuineConflictAt mustInspect mayDecline s :=
  fun _ => not_genuine_of_settled (.inr settled)

end BihLaw.Findings.Bih0452
