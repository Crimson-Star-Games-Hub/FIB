class_name Market
## Càlcul de preus de compra i venda segons l'atribut Mercat negre.
##
## Model de mercat: el venedor **ven per sobre del valor** (comprar = pagar més
## del valor base) i **compra per sota del valor** (vendre = cobrar menys del
## valor base). La diferència és el marge del mercader.
##
## El Mercat negre (habilitat de negociació) millora tots dos preus: redueix el
## que pagues en comprar i augmenta el que cobres en vendre, però **mai** no es
## creuen: el preu de compra sempre és estrictament superior al de venda.

## Corba de rendiments decreixents del Mercat negre.
const MARKET_SCALE := 50.0
## Quants cops el valor base paga un comprador sense cap Mercat negre.
const BUY_BASE_MULT := 1.5
## Reducció màxima (fraccional) del preu de compra amb Mercat negre alt.
const BUY_DISCOUNT_RANGE := 0.4
## Quants cops el valor base cobra un venedor sense cap Mercat negre.
const SELL_BASE_MULT := 0.5
## Bonificació màxima (fraccional) del preu de venda amb Mercat negre alt.
const SELL_BONUS_RANGE := 0.4


## Factor de mercat [0..1) a partir del Mercat negre. Rendiments decreixents.
static func market_factor(mercat: int) -> float:
	var m := clampf(float(mercat), 0.0, float(Attribute.MAX_VALUE))
	return m / (m + MARKET_SCALE)


## Multiplicador de preu en comprar (baixa amb el Mercat negre, sempre > 1.0).
static func buy_multiplier(mercat: int) -> float:
	return BUY_BASE_MULT - market_factor(mercat) * BUY_DISCOUNT_RANGE


## Multiplicador de preu en vendre (puja amb el Mercat negre, sempre < 1.0).
static func sell_multiplier(mercat: int) -> float:
	return SELL_BASE_MULT + market_factor(mercat) * SELL_BONUS_RANGE


## Preu que el venedor et cobra per comprar un objecte (>= 1 Vaina). Sempre
## queda per sobre del valor base: comprar costa més del que val l'objecte.
## `extra_mult` permet aplicar-hi talents (Regateig) sense canviar la corba.
static func buy_price(base_value: int, mercat: int, extra_mult: float = 1.0) -> int:
	return maxi(1, roundi(float(base_value) * buy_multiplier(mercat) * extra_mult))


## Preu que el venedor et paga per vendre un objecte (>= 0 Vaines). Sempre
## queda per sota del preu de compra perquè el mercader no perdi el marge.
## `extra_mult` permet aplicar-hi talents (Regateig) sense canviar la corba.
static func sell_price(base_value: int, mercat: int, extra_mult: float = 1.0) -> int:
	var raw := maxi(0, roundi(float(base_value) * sell_multiplier(mercat) * extra_mult))
	return mini(raw, buy_price(base_value, mercat) - 1)
