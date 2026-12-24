import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-1483: the employment of a dismissed civil servant who is an authorised official of the SBK Ministry of Internal Affairs, while his appeal is pending: ended on the day the decision was served (SBK Zakon o unutarnjim poslovima čl. 61 st. 2) vs not yet, since the appeal delays the dismissal (FBiH Zakon o državnoj službi čl. 52 st. 2, taken over by SBK 7/11)

Formalized in MH-1047.

SBK Zakon o unutarnjim poslovima ('ZUP'), čl. 61 st. 2 (3/97): 'U slučajevima iz točaka 1 do 5 ovog članka radni odnos prestaje danom
uručenja rješenja o prestanku radnog odnosa.' Item 5: 'se utvrdi da svojim radom, stručnim i drugim sposobnostima ne može odgovarati
zahtjevima izvršavanja poslova i zadataka na koje je raspoređena ili ako ne ostvaruje predviđene rezultate rada'.

Zakon o državnoj službi ('ZDS'):
* čl. 52 st. 1: 'Državnog službenika razrješava rukovodilac organa državne službe, prema prethodno pribavljenom mišljenju Agencije, sa
  izuzetkom člana 51., stav 1., tačka h) ovog zakona.'
* čl. 52 st. 2 (st. 4 before 4/12, same words): the civil servant 'može, u roku od 15 dana od prijema odluke o razrješenju, podnijeti
  žalbu Odboru za žalbe. Žalba odlaže izvršenje odluke o razrješenju.'


**Priority (settled in MH-1047 for all the candidates of MH-1007).** The canton took the ZDS over 'kao kantonalni zakon' (Zakon o
preuzimanju, 7/11, čl. 1, in force 2. 7. 2011; čl. 2: in the cantonal and municipal civil service bodies), so both are laws of one
legal order and rank. The interior law is the earlier and special one (one Ministry), the ZDS the later and general one. Each has a
clause that puts itself first:
* ZUP čl. 55: the laws on employment of the staff of the canton's administration 'primjenjuju se i za djelatnike Ministarstva, ako
  zakonom nije drugačije propisano';
* ZDS čl. 47: 'Na državnog službenika primjenjuje se Zakon o radu, ostali zakoni … kojima se uređuju prava i obaveze iz radnih odnosa,
  osim ako ovim zakonom nije drugačije utvrđeno.'
Both are encoded as `overrides`; they point in opposite directions. ZDS čl. 76 st. 2 ('propisi koji su u suprotnosti s odredbama ovog
zakona imaju se uskladiti') orders contrary rules to be changed; it neither repeals them nor says which applies until then, so it is no
`overrides` clause.

Here only the clauses keep the pair open: čl. 61 st. 2 also governs dismissals nobody appeals, so its conditions are not strictly
narrower than those of čl. 52 st. 2 and *specialis* does not apply. Without the clauses *posterior* would settle the pair for the ZDS
(`settled_without_clauses`).

**The witness does not depend on BIH-1482.** Whether items 1 to 5 of čl. 61 may be used against a civil servant at all is the question
there. An unsatisfactory probation is a ground of both laws (ZUP item 5; ZDS čl. 32 st. 3 tač. b, 51 tač. g), so both allow this
dismissal and disagree only on when it takes effect. Two negative ratings (tač. h) would be no safe witness: čl. 52 st. 1 excepts them,
and st. 2 speaks of the civil servant 'iz st. 1' (so they are left out of the scope of čl. 52 st. 2 here).

**'Prigovor' and 'žalba'** (BIH-1484) play no part: čl. 61 st. 2 fixes the day whatever remedy is used.

That a civil servant can be an authorised official: see BIH-1482 (ZUP čl. 26 st. 2, 3, čl. 79; ZDS čl. 5 st. 6).

Modelling choices.
* Situation type: a civil servant of a cantonal body, not a police officer, who has been served a dismissal. Conduct: whether the body
  treats the employment as ended while the appeal is pending.
* 'Prestaje danom uručenja' is read as final, not as an end that an appeal undoes; the law names no exception.
-/

namespace BihLaw.Findings.Bih1483

open BihLaw

def interiorAct : String := "Zakon o unutarnjim poslovima Kantona Središnja Bosna"

def zdsAct : String := "Zakon o državnoj službi u Federaciji Bosne i Hercegovine"

def zupSource (article : String) : Source :=
  { jurisdiction := .canton "Srednjobosanski", rank := .law, act := interiorAct,
    gazette := "Službene novine Kantona Središnja Bosna 3/97, 8/02, 10/02, 17/02, 2/03, 4/05", article }

/-- The ZDS as the canton's own law (7/11 čl. 1). -/
def zdsSource (article : String) : Source :=
  { jurisdiction := .canton "Srednjobosanski", rank := .law, act := zdsAct,
    gazette := "Službene novine Srednjobosanskog kantona 7/11 (Službene novine Federacije BiH 29/03, 23/04, 39/04, 54/04, 67/05, 8/06)",
    article }

/-- The ground on which the decision rests. -/
inductive Ground where
  /-- ZUP čl. 61 st. 1 tač. 1 to 4. -/
  | items1to4
  /-- ZUP čl. 61 st. 1 tač. 5 with ZDS čl. 51 tač. g: the work on probation was unsatisfactory. -/
  | probationFailed
  /-- ZDS čl. 51 tač. h (and ZUP tač. 5). -/
  | twoNegativeRatings
  /-- A ground of ZDS čl. 51 outside čl. 61 ZUP. -/
  | otherZds
  deriving DecidableEq, Repr

/-- A civil servant of a cantonal body, not a police officer, who was served a decision ending the employment. -/
structure Dismissed where
  inMinistry : Bool
  /-- ZUP čl. 26 st. 2, 3. -/
  authorisedOfficial : Bool
  ground : Ground
  /-- He has appealed to the Appeals Board. -/
  appealed : Bool
  /-- Days from receipt of the decision to the appeal. -/
  appealDay : Nat
  /-- The Appeals Board has decided. -/
  appealDecided : Bool
  deriving DecidableEq, Repr

/-- How the body treats the employment after service of the decision. -/
inductive Status where
  | ended
  | continuing
  deriving DecidableEq, Repr

/-- ZUP čl. 61 st. 2 (quoted above). Conditions encoded: the Ministry; an authorised official; a decision on a ground of items 1 to 5,
already served (the situation type). Compliant: the employment has ended. Overrides the ZDS by čl. 55. -/
def interior : Norm Dismissed Status :=
  { source := zupSource "čl. 61 st. 2"
    enacted := 19970314
    scope := fun s => s.inMinistry = true ∧ s.authorisedOfficial = true ∧ s.ground ≠ .otherZds
    overrides := fun src => src.act = zdsAct
    deontic := .duty fun _ x => x = .ended }

/-- ZDS čl. 52 st. 2 with st. 1 (quoted above). Conditions encoded: a dismissal under st. 1 (not tač. h); an appeal within 15 days
of receipt; not yet decided. Compliant: the dismissal is not carried out, the employment goes on. Overrides by čl. 47. -/
def zds : Norm Dismissed Status :=
  { source := zdsSource "čl. 52 st. 2"
    enacted := 20110702
    scope := fun s => s.ground ≠ .twoNegativeRatings ∧ s.appealed = true ∧ s.appealDay ≤ 15 ∧ s.appealDecided = false
    overrides := fun src => src.act = interiorAct
    deontic := .duty fun _ x => x = .continuing }

/-- The two clauses alone (ZUP čl. 55, ZDS čl. 47) leave the pair unsettled: each law puts itself first. -/
theorem unsettled_by_clauses : ¬ Settled interior zds ∧ ¬ Settled zds interior :=
  ⟨fun h => h.2 .express (Or.inr ⟨rfl, rfl, rfl⟩), fun h => h.2 .express (Or.inr ⟨rfl, rfl, rfl⟩)⟩

/-- An authorised official dismissed for unsatisfactory work on probation, who appealed on the tenth day. -/
def witness : Dismissed :=
  { inMinistry := true, authorisedOfficial := true, ground := .probationFailed, appealed := true, appealDay := 10,
    appealDecided := false }

/-- Until the Appeals Board decides, the employment has ended by the interior law (on the day of service) and goes on by the ZDS.
Both laws allow the dismissal itself. The clauses of the two laws point in opposite directions: genuine. -/
theorem conflict : GenuineConflict interior zds :=
  ⟨witness,
    ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, by decide⟩,
      Norm.applies_of_no_exceptions rfl ⟨by decide, rfl, by decide, rfl⟩,
      fun _ ⟨h1, h2⟩ => Status.noConfusion (h1.symm.trans h2)⟩,
    unsettled_by_clauses⟩

/-- Control: without an appeal nothing collides. -/
theorem no_collision_without_appeal (s : Dismissed) (h : s.appealed = false) : ¬ Collide interior zds s :=
  fun hc => Bool.noConfusion (h.symm.trans hc.2.1.1.2.1)

/-- Control: what the finding rests on. Were the two clauses no rules of priority, the later ZDS would prevail and the pair would be
settled. -/
theorem settled_without_clauses :
    Settled { zds with overrides := fun _ => False } { interior with overrides := fun _ => False } := by
  refine ⟨⟨.posterior, rfl, rfl, rfl, by decide, by decide, by decide⟩, ?_⟩
  intro β hp
  cases β with
  | specialis =>
    have h := hp.2.2.1 { witness with appealed := false } ⟨rfl, rfl, by decide⟩
    exact Bool.noConfusion h.2.1
  | posterior => exact absurd hp.2.2.2.2 (by decide)
  | superior =>
    obtain ⟨h, _⟩ := hp
    rcases h with ⟨_, h⟩ | ⟨h, _⟩ | h
    · exact Nat.lt_irrefl _ h
    · exact Jurisdiction.noConfusion h
    · exact h
  | express =>
    cases hp with
    | inl h => exact h
    | inr h => exact h.1

end BihLaw.Findings.Bih1483
