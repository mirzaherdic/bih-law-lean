import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0092: liability of an external administrator: liable to the bank unless he proves he acted conscientiously (ZoB čl. 171 st. 8 with čl. 56 st. 9) vs not liable unless intent or gross negligence is proven by a final decision (Zakon o Agenciji FBiH čl. 8 st. 2)

Zakon o bankama (Službene novine Federacije BiH 27/17, 22/25, 59/26; the corpus's rebuild, no official
consolidated text; čl. 56 and 171 are as enacted in 27/17, 22/25 changed čl. 55 only) and Zakon o
Agenciji za bankarstvo Federacije Bosne i Hercegovine (Službene novine Federacije BiH 75/17, not amended).
Formalized in MH-122.

The Agency may appoint an external administrator in a bank (ZoB čl. 170, 171). 'Na eksternog upravnika
primjenjuju se odredbe ovoga zakona koje se odnose na odredbe člana 67. stav (1) ovoga zakona i odredbe
čl. 55. i 56. ovoga zakona' (čl. 171 st. 8), and čl. 56 st. 9 makes the supervisory board members liable
to the bank for damage from their acts or omissions in their duties 'osim ako ne dokažu da su … postupali
savjesno': fault presumed, the burden of proving due care on the person. The Zakon o Agenciji names
'privremene/eksterne upravnike' among the persons who 'ne odgovaraju za štetu koja nastane prilikom
obavljanja dužnosti u primjeni propisa kojima se uređuju banke …, osim ako se … pravomoćnom odlukom dokaže
da su … namjerno ili grubom nepažnjom' (čl. 8 st. 2; st. 3: also after their duties end). For damage from
ordinary negligence the first makes the administrator liable, the second excludes liability.

Modelling choices.
* Situation: the bank's claim against a person for damage from his acts or omissions in duties under
  the banking regulations: the person's role, whether the damage arose so, whether he proves he acted
  conscientiously (ZoB čl. 56 st. 9), and whether intent or gross negligence is proven by a final
  decision (ZoA čl. 8 st. 2).
* Conduct: whether the court holds the person liable to the bank for the damage.
* The fault standards are what the two norms say about liability, so they are in the deontic content:
  ZoB makes the person liable exactly when he does not prove due care; ZoA allows liability only where
  intent or gross negligence is proven. The norms' scopes are the persons and the damage they govern:
  ZoB the external administrator of a bank, ZoA every person of čl. 8 st. 2 (the Agency, its director
  and staff, the advisers, administrators, special administrators and liquidators it appoints, and the
  others acting in supervision or restructuring), for every financial organisation the Agency
  supervises. Writing the fault standards into the scopes instead would make the norms' conditions
  cross by construction (each would then govern only the cases where its own standard leads to its own
  result) and leave the priority to *lex posterior* alone.
* ZoB čl. 67 st. 3 (the management board's liability, 'pažnjom dobrog i savjesnog privrednika') is not
  applied to the administrator: čl. 171 st. 8 cites only čl. 67 st. 1. Čl. 56 is applied whole; that
  its st. 9 speaks of 'članovi nadzornog odbora' is what 'primjenjuju se' adapts.
* Priority: one legal order and rank, two acts. ZoB čl. 171 st. 8 with čl. 56 st. 9 is narrower
  (external administrators of banks only) and older (27/17 in force 20. 4. 2017, čl. 254); the Zakon o
  Agenciji is the later act (75/17, in force 12. 10. 2017, čl. 54): *lex posterior generalis* against
  *lex prior specialis* (`unsettled_specialis_posterior`). Neither says it applies notwithstanding the
  other or yields to it.
-/

namespace BihLaw.Findings.Bih0092

/-- The persons ZoA čl. 8 st. 2 names, as far as the claim needs them. -/
inductive Role where
  /-- An external administrator appointed by the Agency in a bank (ZoB čl. 170, 171). -/
  | externalAdministrator
  /-- Any other person of ZoA čl. 8 st. 2: the Agency, its director, deputy and authorised persons,
  advisers, special administrators, liquidators, others acting in supervision or restructuring. -/
  | otherListed
  deriving Repr, DecidableEq

/-- The bank's claim against a person for damage. -/
structure Claim where
  role : Role
  /-- The damage arose from the person's acts or omissions in his duties under the banking
  regulations (ZoB čl. 56 st. 9: 'kao posljedica činjenja, nečinjenja ili propuštanja ispunjavanja
  njihovih dužnosti'; ZoA čl. 8 st. 2: 'prilikom obavljanja dužnosti u primjeni propisa kojima se
  uređuju banke …'). -/
  damageInDuties : Bool
  /-- The person proves he acted conscientiously, by the professional and ethical standards of the
  Agency's bylaws (ZoB čl. 56 st. 9). -/
  provesDueCare : Bool
  /-- A final decision of the competent body proves intent or gross negligence (ZoA čl. 8 st. 2). -/
  intentOrGrossProven : Bool
  deriving Repr

/-- Conduct: the court holds the person liable to the bank for the damage. -/
abbrev Liable := Bool

def zobSource (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o bankama",
    gazette := "Službene novine Federacije BiH 27/17, 22/25, 59/26", article }

def zoaSource (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law,
    act := "Zakon o Agenciji za bankarstvo Federacije Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 75/17", article }

/-- ZoB čl. 171 st. 8: "Na eksternog upravnika primjenjuju se odredbe ovoga zakona koje se odnose na
odredbe člana 67. stav (1) ovoga zakona i odredbe čl. 55. i 56. ovoga zakona." Čl. 56 st. 9: "Članovi
nadzornog odbora banke solidarno odgovaraju banci za štetu koja nastane kao posljedica činjenja,
nečinjenja ili propuštanja ispunjavanja njihovih dužnosti, osim ako ne dokažu da su u ispunjavanju
svojih dužnosti obavljanja nadzora nad upravljanjem bankom postupali savjesno u skladu sa profesionalnim
i etičkim standardima propisanim podzakonskim aktima Agencije."

Conditions encoded: an external administrator; damage from his acts or omissions in his duties.
Compliant: liable exactly when he does not prove that he acted conscientiously. -/
def administratorLiability : Norm Claim Liable :=
  { source := zobSource "čl. 171 st. 8, čl. 56 st. 9"
    enacted := 20170420
    scope := fun c => c.role = .externalAdministrator ∧ c.damageInDuties = true
    deontic := .duty fun c liable => (liable = true ↔ c.provesDueCare = false) }

/-- ZoA čl. 8 st. 2: "Agencija, direktor, zamjenik direktora i ovlaštena lica u Agenciji, lica koja je
Agencija imenovala za savjetnike, privremene/eksterne upravnike, posebne upravnike ili likvidatore, kao i
druga lica koja po rješenju Agencije ili na osnovu zakona u postupku supervizije finansijskih organizacija
ili restrukturiranja banke obavljaju dužnosti utvrđene zakonom, ne odgovaraju za štetu koja nastane
prilikom obavljanja dužnosti u primjeni propisa kojima se uređuju banke, mikrokreditne organizacije,
davaoci lizinga, društva za faktoring i druge finansijske organizacije, osim ako se u odgovarajućem
postupku pred nadležnim organom pravomoćnom odlukom dokaže da su određenu radnju iz koje je nastupila
štetna posljedica učinili ili propustili učiniti namjerno ili grubom nepažnjom."

Conditions encoded: a person of the list (every `Role`); damage in performing duties under the
regulations. Compliant: liable only if intent or gross negligence is proven by a final decision. -/
def immunity : Norm Claim Liable :=
  { source := zoaSource "čl. 8 st. 2"
    enacted := 20171012
    scope := fun c => c.damageInDuties = true
    deontic := .duty fun c liable => liable = true → c.intentOrGrossProven = true }

/-- Witness: an external administrator negligently, not grossly, lets a collateral lapse; the bank
sues him; he cannot prove he acted conscientiously, and no intent or gross negligence is proven. -/
def witness : Claim :=
  { role := .externalAdministrator, damageInDuties := true, provesDueCare := false,
    intentOrGrossProven := false }

theorem collide : Collide administratorLiability immunity witness := by
  refine ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩, Norm.applies_of_no_exceptions rfl rfl, ?_⟩
  intro liable ⟨hzob, hzoa⟩
  have hl : liable = true := hzob.2 rfl
  exact Bool.noConfusion (hzoa hl)

/-- ZoB's rule is strictly narrower: it governs external administrators only, ZoA every person of
čl. 8 st. 2. -/
theorem moreSpecific : MoreSpecific administratorLiability immunity :=
  ⟨fun _ h => h.2,
    ⟨{ role := .otherListed, damageInDuties := true, provesDueCare := false,
        intentOrGrossProven := false }, rfl, fun h => Role.noConfusion h.1⟩⟩

/-- The witness in words: the Agency appoints an external administrator in a bank (ZoB čl. 171); by
ordinary negligence he lets a collateral lapse and the bank sues him. Under ZoB čl. 171 st. 8 and
čl. 56 st. 9 he is liable, since he cannot prove that he acted conscientiously; under ZoA čl. 8 st. 2 he
is not, since neither intent nor gross negligence is proven. The court cannot both award and refuse the
claim. ZoB is the special and earlier law, the Zakon o Agenciji the general and later one: the priority
rules point opposite ways, so the conflict is genuine. -/
theorem conflict : GenuineConflict administratorLiability immunity :=
  have h := unsettled_specialis_posterior (a := administratorLiability) (b := immunity)
    ⟨rfl, rfl, moreSpecific⟩ ⟨rfl, rfl, by decide, by decide, by decide⟩
  ⟨witness, collide, h.1, h.2⟩

end BihLaw.Findings.Bih0092
