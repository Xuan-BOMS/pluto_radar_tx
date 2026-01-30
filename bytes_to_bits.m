function bits = bytes_to_bits(bytes)
% Convert uint8 bytes to a column vector of bits (MSB first).
bytes = uint8(bytes(:));
num_bytes = numel(bytes);
bits = zeros(num_bytes * 8, 1, 'uint8');
idx = 1;
for i = 1:num_bytes
    b = bytes(i);
    for k = 7:-1:0
        bits(idx) = bitget(b, k+1);
        idx = idx + 1;
    end
end
bits = double(bits);
end
