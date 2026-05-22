package utils;

import javax.crypto.Cipher;
import javax.crypto.spec.SecretKeySpec;
import javax.crypto.spec.IvParameterSpec; // Added for IV
import java.util.Base64;

public class EncryptionUtil {

    public static String encrypt(String strToEncrypt, String base64Key, String algorithm) throws Exception {
        byte[] decodedKey = Base64.getDecoder().decode(base64Key);
        SecretKeySpec secretKey = new SecretKeySpec(decodedKey, "AES");
        
        Cipher cipher = Cipher.getInstance(algorithm);
        byte[] iv = new byte[16]; 
        IvParameterSpec ivSpec = new IvParameterSpec(iv);
        
        cipher.init(Cipher.ENCRYPT_MODE, secretKey, ivSpec);
        
        byte[] encrypted = cipher.doFinal(strToEncrypt.getBytes("UTF-8"));
        return Base64.getEncoder().encodeToString(encrypted);
    }

    public static String decrypt(String strToDecrypt, String base64Key, String algorithm) throws Exception {
        byte[] decodedKey = Base64.getDecoder().decode(base64Key);
        SecretKeySpec secretKey = new SecretKeySpec(decodedKey, "AES");
        
        Cipher cipher = Cipher.getInstance(algorithm);
        
        byte[] iv = new byte[16];
        IvParameterSpec ivSpec = new IvParameterSpec(iv);
        
        cipher.init(Cipher.DECRYPT_MODE, secretKey, ivSpec);
        
        byte[] decodedValue = Base64.getDecoder().decode(strToDecrypt);
        return new String(cipher.doFinal(decodedValue), "UTF-8");
    }
}