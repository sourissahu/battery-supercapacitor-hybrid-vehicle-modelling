function Vref = vref_lookup(v)
%VREF_LOOKUP Speed-dependent supercapacitor reference voltage.
%   Vref = VREF_LOOKUP(v) returns the reference voltage (V) for the
%   supercapacitor given the vehicle speed v (m/s). As speed rises, Vref
%   falls so the supercapacitor has headroom to absorb regenerative energy.
%
%   Schedule from: S. Sahu, R. Dutt, A. Acharyya, ISCAS 2021,
%   DOI 10.1109/ISCAS51556.2021.9401476
%
%       v < 3         ->  58.5 V
%       3 <= v < 7    ->  54   V
%       7 <= v < 10   ->  50   V
%       v >= 10       ->  48   V
%
%   The paper does not state which band holds the exact boundary speeds
%   (3 and 7 m/s); here each boundary belongs to the higher-speed band,
%   and 10 m/s belongs to the top band as the paper states (v >= 10).
%   v may be a scalar or an array.

Vref = 58.5 * ones(size(v));
Vref(v >= 3)  = 54;
Vref(v >= 7)  = 50;
Vref(v >= 10) = 48;
end
