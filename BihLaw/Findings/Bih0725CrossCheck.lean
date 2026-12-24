import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0725, cross-check (MH-1119)

Second formalization, written without reading `BihLaw.Findings.Bih0725` or the finding's explanation
(`docs/method/cross-check.md`). Written from the claim and the texts in `corpus/`.

**The cantonal law** (Zakon o prostornom uređenju i građenju ZDK 17/23, 12/26):

* čl. 45 st. 1: the holder of preparation entrusts the making of planning documents first of all to the canton's own
  administrative organisation, the Kantonalni zavod za urbanizam i prostorno uređenje.
* čl. 45 st. 2: "Izuzetno od odredbe stava (1) ovog člana, nosilac pripreme može izradu detaljnog planskog dokumenta
  (zoning plana, regulacionog plana, urbanističkog projekta i plana parcelacije) povjeriti i drugim pravnim licima
  kojima su zakonom ili odlukom o osnivanju povjereni poslovi izrade planskih dokumenata."
* čl. 45 st. 3: "Ukoliko nisu ispunjeni uslovi iz stava (1) i (2) ovog člana, izbor nosioca izrade planskog dokumenta,
  nosilac pripreme može izvršiti u skladu sa propisima koji regulišu javne nabavke …". čl. 21 st. 2–3 say the same for
  the town and municipal services.

**The federal law** (Zakon o prostornom planiranju i korištenju zemljišta 2/06 … 72/24):

* čl. 26 st. 1: "Izrada planskog dokumenta može se povjeriti pravnom licu registriranom za obavljanje tih poslova (u
  daljnjem tekstu: nosilac izrade dokumenta)." St. 2: "Izbor nosioca izrade planskog dokumenta izvršit će nosilac pripreme
  za izradu planskog dokumenta u skladu sa Zakonom o javnim nabavkama Bosne i Hercegovine …".
* čl. 24 st. 4: cantonal law determines who the *holder of preparation* of a cantonal or municipal document is; it leaves
  the choice of the *maker* to čl. 26. čl. 116a: cantonal laws must be aligned with this law.

**The state law** (Zakon o javnim nabavkama 39/14, 59/22, 50/24):

* čl. 6: contracts are awarded "primjenjujući postupke definirane ovim zakonom". čl. 2 st. 1 tač. a: a public contract
  is "ugovor s finansijskim interesom". čl. 10, 10a–10f: contracts the law does not apply to; čl. 10c st. 1: a contract
  with a legal person the authority supervises as its own unit (a), which does over 80% of its work for it (b) and has no
  direct private capital but a non-controlling one (c); st. 5: cooperation of contracting authorities.

**Readings.**

* čl. 26 st. 2 cites the procurement law with "br. 9/04"; it is read as the procurement law in force (39/14, whose čl. 124
  repealed the earlier one).
* An award čl. 10–10f leave outside the procurement law, or without financial interest, counts as made "u skladu sa"
  that law without a procedure: no conflict there (`no_collision_when_exempt`). The cantonal law asks for none of those
  conditions: being charged with planning by a law or a founding act is not supervision by *this* holder of preparation,
  a share of activity, or an exclusion of private capital.
* St. 3 sends to procurement only where st. 1 and 2 are not met, so st. 2 is an award without it.
* The negotiated procedure without a notice (čl. 21) and the direct agreement for small values (čl. 87) are procedures of
  the procurement law; they fall under `postupkomJN`.
* "Plan parcelacije" is not on the federal list of planning documents (čl. 6 st. 2): outside the federal duty.
-/

namespace BihLaw.Findings.Bih0725CrossCheck

open BihLaw

/-- The kinds of planning document (cantonal čl. 24 st. 1; federal čl. 6 st. 2 has all but the last). -/
inductive Vrsta where
  | prostorniPlan
  | urbanistickiPlan
  | zoningPlan
  | regulacioniPlan
  | urbanistickiProjekat
  | planParcelacije
  deriving Repr, DecidableEq

/-- "detaljnog planskog dokumenta (zoning plana, regulacionog plana, urbanističkog projekta i plana parcelacije)"
(cantonal čl. 45 st. 2). -/
def Vrsta.detaljni : Vrsta → Bool
  | .zoningPlan | .regulacioniPlan | .urbanistickiProjekat | .planParcelacije => true
  | _ => false

/-- A holder of preparation about to give the making of a planning document to a legal person. -/
structure Situation where
  /-- the document is one the canton, a town or a municipality in Zeničko-dobojski kanton adopts -/
  dokumentZDK : Bool
  vrsta : Vrsta
  /-- "drugo pravno lice": a legal person other than the administrative organisation of čl. 45 st. 1 -/
  drugoPravnoLice : Bool
  /-- "kojima su zakonom … povjereni poslovi izrade planskih dokumenata" -/
  povjerenoZakonom : Bool
  /-- "… ili odlukom o osnivanju" -/
  povjerenoOdlukomOOsnivanju : Bool
  /-- registered for making planning documents (federal čl. 26 st. 1) -/
  registrovano : Bool
  /-- the contract has a financial interest (ZJN čl. 2 st. 1 tač. a) -/
  finansijskiInteres : Bool
  /-- ZJN čl. 10c st. 1 tač. a -/
  nadzorKaoNadPoslovnomJedinicom : Bool
  /-- ZJN čl. 10c st. 1 tač. b: percentage of its activity done for the supervising authority -/
  procenatZaOrgan : Nat
  /-- ZJN čl. 10c st. 1 tač. c: direct private capital other than the permitted non-controlling share -/
  privatniKapital : Bool
  /-- cooperation of contracting authorities that meets ZJN čl. 10c st. 5, or st. 4 -/
  saradnjaOrgana : Bool
  /-- another exclusion of ZJN čl. 10, 10a, 10b, 10d, 10e or 10f -/
  drugoIzuzece : Bool
  deriving Repr, DecidableEq

/-- How the maker is chosen. -/
inductive Conduct where
  /-- by a procedure of the procurement law -/
  | postupkomJN
  /-- entrusted directly, without any such procedure -/
  | neposredno
  deriving Repr, DecidableEq

def zdk (article : String) : Source :=
  { jurisdiction := .canton "Zeničko-dobojski", rank := .law,
    act := "Zakon o prostornom uređenju i građenju",
    gazette := "Službene novine Zeničko-dobojskog kantona 17/23, 12/26", article }

def fbih (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law,
    act := "Zakon o prostornom planiranju i korištenju zemljišta na nivou Federacije Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 2/06, 72/07, 32/08, 4/10, 13/10, 45/10, 85/21, 92/21, 72/24", article }

/-- The award falls outside the procurement law (ZJN čl. 2 st. 1 tač. a; čl. 10–10f). -/
def IzvanZJN (s : Situation) : Prop :=
  s.finansijskiInteres = false ∨
    (s.nadzorKaoNadPoslovnomJedinicom = true ∧ 80 < s.procenatZaOrgan ∧ s.privatniKapital = false) ∨
    s.saradnjaOrgana = true ∨ s.drugoIzuzece = true

/-- čl. 45 st. 2 (for town and municipal services also čl. 21 st. 2): the holder of preparation may entrust a detailed
document to another legal person charged by law or by its founding act with making planning documents; by st. 3 the
procurement rules come in only where this condition is not met. -/
def neposrednoPovjeravanje : Norm Situation Conduct :=
  { source := zdk "čl. 45 st. 2–3",
    enacted := 20231125,
    scope := fun s => s.dokumentZDK = true ∧ s.vrsta.detaljni = true ∧ s.drugoPravnoLice = true ∧
      (s.povjerenoZakonom = true ∨ s.povjerenoOdlukomOOsnivanju = true),
    deontic := .permission fun _ c => c = .neposredno }

/-- Federal čl. 26 st. 2 with st. 1 and čl. 6 st. 2: the holder of preparation chooses the legal person, registered for the
work, that makes a planning document in accordance with the procurement law: by one of its procedures (ZJN čl. 6),
unless that law leaves the award outside it. -/
def izborPoZJN : Norm Situation Conduct :=
  { source := fbih "čl. 26 st. 2",
    enacted := 20060126,
    scope := fun s => s.vrsta ≠ .planParcelacije ∧ s.drugoPravnoLice = true ∧ s.registrovano = true,
    deontic := .duty fun s c => c = .postupkomJN ∨ IzvanZJN s }

/-- The witness: a regulatory plan, and a planning institute founded by another body, paid for the work. -/
def witness : Situation :=
  { dokumentZDK := true, vrsta := .regulacioniPlan, drugoPravnoLice := true, povjerenoZakonom := false,
    povjerenoOdlukomOOsnivanju := true, registrovano := true, finansijskiInteres := true,
    nadzorKaoNadPoslovnomJedinicom := false, procenatZaOrgan := 10, privatniKapital := false,
    saradnjaOrgana := false, drugoIzuzece := false }

theorem unsettled : ¬ Settled neposrednoPovjeravanje izborPoZJN ∧ ¬ Settled izborPoZJN neposrednoPovjeravanje :=
  unsettled_of_order_ne (by simp [neposrednoPovjeravanje, izborPoZJN, zdk, fbih]) (fun h => h) (fun h => h)

/-- A municipality in the canton needs a regulatory plan. A registered planning institute, charged with making planning
documents by the act of another body that founded it, would make it for payment; the municipality does not supervise the
institute. The cantonal law lets the municipality entrust the plan to it directly; the federal law requires the choice
to follow the procurement law, which exempts no such award. -/
theorem conflict : GenuineConflict neposrednoPovjeravanje izborPoZJN := by
  refine ⟨witness, ⟨?_, ?_, ?_⟩, unsettled⟩
  · exact Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl, Or.inr rfl⟩
  · exact Norm.applies_of_no_exceptions rfl ⟨by decide, rfl, rfl⟩
  · refine ⟨.neposredno, rfl, ?_⟩
    show ¬ (Conduct.neposredno = .postupkomJN ∨ IzvanZJN witness)
    simp [IzvanZJN, witness]

/-- Where the procurement law does not apply to the award (an in-house maker, čl. 10c, or another exclusion), the direct
entrusting honours the federal law too. -/
theorem no_collision_when_exempt {s : Situation} (h : IzvanZJN s) : ¬ Collide neposrednoPovjeravanje izborPoZJN s := by
  intro ⟨_, _, _, _, hn⟩
  exact hn (Or.inr h)

end BihLaw.Findings.Bih0725CrossCheck
