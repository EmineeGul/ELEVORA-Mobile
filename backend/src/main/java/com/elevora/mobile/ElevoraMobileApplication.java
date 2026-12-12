package com.elevora.mobile;

import org.springframework.boot.SpringApplication;
import org.springframework.boot.autoconfigure.SpringBootApplication;
import org.springframework.core.env.Profiles;

@SpringBootApplication
public class ElevoraMobileApplication {

	public static void main(String[] args) {
		var context = SpringApplication.run(ElevoraMobileApplication.class, args);
		if (context.getEnvironment().acceptsProfiles(Profiles.of("local-provision"))) {
			context.close();
		}
	}

}
