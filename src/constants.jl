# Irrational constants missing from IrrationalConstants. They are only ever multiplied by a value
# (never by each other, never negated), so Float32 inputs stay Float32.
IrrationalConstants.@irrational degtorad 0.017453292519943295 big(π) / 180
IrrationalConstants.@irrational degtoradsq 0.0003046174197867086 (big(π) / 180)^2
IrrationalConstants.@irrational radtodeg 57.29577951308232 180 / big(π)
IrrationalConstants.@irrational pisq 9.869604401089358 big(π)^2
IrrationalConstants.@irrational halfsqrtpi 0.886226925452758 sqrt(big(π)) / 2
