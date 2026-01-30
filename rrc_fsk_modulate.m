function waveform = rrc_fsk_modulate(bits, sample_rate, symbol_rate, alpha, num_taps, freq_sep_hz)
% 4-RRC-FSK modulator for RoboMaster radar broadcast.
% Mapping: 00->-3, 01->-1, 10->1, 11->3.

bits = bits(:) > 0;
if mod(numel(bits), 2) ~= 0
    bits = [bits; 0];
end

% Bits to symbols (2 bits per symbol)
bit_pairs = reshape(bits, 2, []).';
idx = bit_pairs(:,1) * 2 + bit_pairs(:,2); % 0..3
symbols = -3 + 2 * double(idx);            % -3,-1,1,3

sps = sample_rate / symbol_rate;
if abs(sps - round(sps)) > 1e-6
    error('Samples per symbol must be integer.');
end
sps = round(sps);

rrc_taps = design_rrc_taps(alpha, sps, num_taps);

% Pulse shaping for instantaneous frequency
freq_pulse = upfirdn(symbols, rrc_taps, sps, 1);

% Convert to instantaneous frequency (Hz) and integrate to phase
freq_inst = freq_sep_hz * freq_pulse;
phase = 2 * pi * cumsum(freq_inst) / sample_rate;
waveform = exp(1j * phase);

end

function taps = design_rrc_taps(alpha, sps, num_taps)
% Design RRC taps and adjust length to num_taps.
span = ceil((num_taps - 1) / sps);
if exist('rcosdesign', 'file') == 2
    taps = rcosdesign(alpha, span, sps, 'sqrt');
else
    error('rcosdesign not found. Install Communications Toolbox.');
end

% Adjust length to requested num_taps
if numel(taps) > num_taps
    start_idx = floor((numel(taps) - num_taps) / 2) + 1;
    taps = taps(start_idx:start_idx + num_taps - 1);
elseif numel(taps) < num_taps
    pad = num_taps - numel(taps);
    taps = [taps, zeros(1, pad)];
end

taps = taps(:);
end
