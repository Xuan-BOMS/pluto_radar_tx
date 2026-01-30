% run_pluto_0A01_tx.m
% Transmit 0x0A01 packets over PlutoSDR using 4-RRC-FSK.
% Edit the CONFIG section to change team and packet payload.

clear; clc;

%% ========== CONFIG ==========
TEAM_MODE = 'red';              % 'red' or 'blue'
RADIO_ID = 'usb:0';             % PlutoSDR device id ('' to auto)
TX_GAIN_DB = -10;               % PlutoSDR TX gain (must be <= 0)
SEND_INTERVAL_S = 0.1;          % 10 Hz by default

% Waveform parameters (from rulebook broadcast source)
SAMPLE_RATE = 2e6;              % 2 MSPS
SYMBOL_RATE = 250e3;            % 0.25 MBaud
ALPHA = 0.25;                   % RRC rolloff
NUM_TAPS = 88;                  % RRC taps
FREQ_SEP_HZ = SYMBOL_RATE / 4;  % Adjacent spacing = 0.5*symbol rate

% 0x0A01 payload (cm) - edit as needed
POS.hero_x = 100; POS.hero_y = 200;
POS.engineer_x = 150; POS.engineer_y = 250;
POS.infantry3_x = 300; POS.infantry3_y = 350;
POS.infantry4_x = 400; POS.infantry4_y = 450;
POS.aerial_x = 500; POS.aerial_y = 550;
POS.sentry_x = 600; POS.sentry_y = 650;

%% ========== PATHS ==========
addpath('D:\RM\radar\ploto_matlab');

%% ========== TEAM SETTINGS ==========
team_mode = lower(TEAM_MODE);
switch team_mode
    case 'red'
        center_freq = 433.2e6;
    case 'blue'
        center_freq = 433.92e6;
    otherwise
        error('TEAM_MODE must be ''red'' or ''blue''.');
end

%% ========== BUILD PACKET (0x0A01) ==========
cmd = struct();
cmd.cmd_id = hex2dec('0A01');
cmd.packet_len = 24;
cmd.hero_x = POS.hero_x;
cmd.hero_y = POS.hero_y;
cmd.engineer_x = POS.engineer_x;
cmd.engineer_y = POS.engineer_y;
cmd.infantry3_x = POS.infantry3_x;
cmd.infantry3_y = POS.infantry3_y;
cmd.infantry4_x = POS.infantry4_x;
cmd.infantry4_y = POS.infantry4_y;
cmd.aerial_x = POS.aerial_x;
cmd.aerial_y = POS.aerial_y;
cmd.sentry_x = POS.sentry_x;
cmd.sentry_y = POS.sentry_y;

packet_bytes = helpers.build_robomaster_packet(cmd);
packet_bits = bytes_to_bits(packet_bytes);

%% ========== MODULATE 4-RRC-FSK ==========
waveform = rrc_fsk_modulate(packet_bits, SAMPLE_RATE, SYMBOL_RATE, ALPHA, NUM_TAPS, FREQ_SEP_HZ);

samples_per_interval = round(SAMPLE_RATE * SEND_INTERVAL_S);
if samples_per_interval < numel(waveform)
    warning('Packet waveform longer than interval; using one-shot length.');
    samples_per_interval = numel(waveform);
end
pad_len = samples_per_interval - numel(waveform);
frame = [waveform; zeros(pad_len, 1)];

%% ========== TRANSMIT ==========
if exist('sdrtx', 'file') ~= 2
    error('sdrtx not found. Ensure Communications Toolbox Support Package for PlutoSDR is installed.');
end

if isempty(RADIO_ID)
    tx = sdrtx('Pluto', ...
        'CenterFrequency', center_freq, ...
        'BasebandSampleRate', SAMPLE_RATE, ...
        'Gain', TX_GAIN_DB);
else
    tx = sdrtx('Pluto', ...
        'CenterFrequency', center_freq, ...
        'BasebandSampleRate', SAMPLE_RATE, ...
        'Gain', TX_GAIN_DB, ...
        'RadioID', RADIO_ID);
end

fprintf('Transmitting 0x0A01 at %.2f MHz (%s).\n', center_freq/1e6, team_mode);
fprintf('Press Ctrl+C to stop.\n');

tx.transmitRepeat(frame);

while true
    pause(1);
end
