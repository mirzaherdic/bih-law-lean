import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-2152, cross-check (MH-1927)

Second formalization, written without reading `BihLaw.Findings.Bih2152` or the finding's explanation
(`docs/method/cross-check.md`). Written from the claim and the text in `corpus/`.

**Law.**

* Pravilnik o postupku, dokaznim sredstvima i načinu upisa državljanstva Federacije … (Službene novine Federacije BiH
  85/16, 38/22, 26/25) čl. 35: "Za prestanak državljanstva Federacije na osnovu otpusta, u skladu sa članom 20. Zakona,
  stranka je dužna uz zahtjev priložiti: … e) izvod iz kaznene evidencije izdat od nadležnog organa koji vodi tu
  evidenciju prema mjestu rođenja lica (uvjerenje o nekažnjavanju), a ako je osuđen na kaznu zatvora u Federaciji - da je
  ta kazna izdržana;"
* Zakon o državljanstvu Federacije Bosne i Hercegovine (34/16) čl. 20: "Državljaninu Federacije koji živi na teritoriji
  Federacije može biti odobren otpust … a) da ima 18 godina; b) da protiv tog lica nije pokrenut krivični postupak … ili da
  je osuđeno na kaznu zatvora u Federaciji i da je tu kaznu izdržalo; …". Children are released under čl. 21, with the
  papers of čl. 36 of the rulebook, where no such extract is asked for.
* Zakon o krivičnom postupku Federacije Bosne i Hercegovine (35/03 … 74/20) čl. 227 st. 4: "Niko nema pravo tražiti od
  građana da podnose dokaze o svojoj osuđivanosti, odnosno neosuđivanosti." St. 3 lets citizens have data on their
  convictions "na njihov zahtjev … ako su im ti podaci potrebni radi ostvarivanja njihovih prava"; st. 1 and 2 say which
  bodies may get the data themselves. No paragraph has an exception 'osim ako'.

*Readings.*

* The party's duty to enclose the extract is the power of the ministries to demand it: the application goes to the
  cantonal ministry and is decided by the Federal one (čl. 34 st. 2 and 3 of the citizenship law).
* No law orders this paper. Čl. 20 tač. b makes a served sentence a condition, which the body can check itself (čl. 227 st. 2
  aside, čl. 34 st. 3 of the same law has the cantonal ministry obtain what is missing). Čl. 48 st. 1 lets the minister
  regulate "dokazna sredstva", with no word on čl. 227 st. 4; `no_collision_if_law_lifts_ban` is the reading that
  takes that clause as an exception, and it removes the conflict.
* "Niko" is not limited to criminal proceedings: `no_collision_if_only_criminal_proceedings` is the other reading.
* A bylaw against a law of the same legal order: later date and special subject do not settle it, and the law prevails
  (`law_prevails`).
-/

namespace BihLaw.Findings.Bih2152CrossCheck

open BihLaw

/-- A body has a matter of a natural person before it. -/
structure Situation where
  /-- an application for the end of the citizenship of the Federation by release ("otpust") -/
  releaseApplication : Bool
  /-- the applicant is a citizen of the Federation, and so of BiH (čl. 2 st. 1 of the citizenship law) -/
  citizen : Bool
  age : Nat
  /-- lives on the territory of the Federation -/
  livesInFederation : Bool
  /-- the paper is asked for in criminal proceedings -/
  criminalProceedings : Bool
  deriving Repr, DecidableEq

/-- What the body does: whether it demands the extract from the criminal record, the certificate of no convictions. -/
structure Conduct where
  demandsProof : Bool
  deriving Repr, DecidableEq

/-- Čl. 35 tač. e, for applications under čl. 20 of the law: a citizen of the Federation, 18 or older, living there.
Points b to d of čl. 20 are what the enclosed papers are to show. In force 29 October 2016. -/
def mayDemand : Norm Situation Conduct :=
  { source :=
      { jurisdiction := .fbih, rank := .bylaw,
        act := "Pravilnik o postupku, dokaznim sredstvima i načinu upisa državljanstva Federacije Bosne i Hercegovine u \
          matičnu knjigu rođenih i matičnu knjigu državljana",
        gazette := "Službene novine Federacije BiH 85/16, 38/22, 26/25", article := "čl. 35 tač. e" }
    enacted := 20161029
    scope := fun s => s.releaseApplication = true ∧ s.citizen = true ∧ 18 ≤ s.age ∧ s.livesInFederation = true
    deontic := .permission fun _ c => c.demandsProof = true }

def zkp : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o krivičnom postupku Federacije Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 35/03, 37/03 (ispr.), 56/03 (ispr.), 78/04, 28/05, 55/06, 27/07, 53/07, \
      9/09, 12/10, 8/13, 59/14, 74/20",
    article := "čl. 227 st. 4" }

/-- Čl. 227 st. 4: nobody may demand from citizens proof of their convictions or of having none. -/
def noDemand : Norm Situation Conduct :=
  { source := zkp
    enacted := 20030801
    scope := fun s => s.citizen = true
    deontic := .duty fun _ c => c.demandsProof = false }

/-- A citizen of the Federation, 30 years old and living there, applies for release. -/
def witness : Situation :=
  { releaseApplication := true, citizen := true, age := 30, livesInFederation := true, criminalProceedings := false }

theorem witness_mayDemand : mayDemand.applies witness :=
  ⟨⟨rfl, rfl, by decide, rfl⟩, by intro e he; cases he⟩

theorem witness_noDemand : noDemand.applies witness :=
  ⟨rfl, by intro e he; cases he⟩

/-- **The conflict.** A citizen applies for release from the citizenship of the Federation. The rulebook has the ministry
demand a certificate of no convictions; the law says nobody may demand that from a citizen. -/
theorem conflict : GenuineConflict mayDemand noDemand := by
  refine ⟨witness, ⟨witness_mayDemand, witness_noDemand, ⟨true⟩, rfl, by simp [noDemand]⟩, ?_⟩
  exact unsettled_of_rank_ne (by simp [mayDemand, noDemand, zkp]) (fun h => h) (fun h => h)

/-- The law is the norm to apply, although the rulebook is later. -/
theorem law_prevails : Prevails noDemand mayDemand witness :=
  (superior_beats_posterior (by simp [SameOrder, mayDemand, noDemand, zkp])
    (by simp [mayDemand, noDemand, zkp, Rank.Above, Rank.level]) (fun h => h) (fun h => h)
    witness_noDemand witness_mayDemand).2

/-- The ban with čl. 48 st. 1 of the citizenship law ("dokazna sredstva") read as lifting it for these applications. -/
def noDemandLifted : Norm Situation Conduct :=
  { noDemand with
    exceptions :=
      [{ source :=
          { jurisdiction := .fbih, rank := .law, act := "Zakon o državljanstvu Federacije Bosne i Hercegovine",
            gazette := "Službene novine Federacije BiH 34/16", article := "čl. 48 st. 1" }
         holds := fun s => s.releaseApplication = true }] }

/-- Control: on that reading nothing collides. -/
theorem no_collision_if_law_lifts_ban (s : Situation) : ¬ Collide mayDemand noDemandLifted s := by
  intro hc
  exact hc.2.1.2 _ (List.mem_singleton.mpr rfl) hc.1.1.1

/-- The ban read as a rule for criminal proceedings only. -/
def noDemandCriminal : Norm Situation Conduct :=
  { noDemand with scope := fun s => s.citizen = true ∧ s.criminalProceedings = true }

/-- Control: on that reading an application outside criminal proceedings meets no ban. -/
theorem no_collision_if_only_criminal_proceedings (s : Situation) (h : s.criminalProceedings = false) :
    ¬ Collide mayDemand noDemandCriminal s := by
  intro hc
  have := hc.2.1.1.2
  rw [h] at this
  cases this

end BihLaw.Findings.Bih2152CrossCheck
