package com.mymovie.gateway;

import com.mymovie.gateway.config.JwtProperties;
import org.springframework.boot.SpringApplication;
import org.springframework.boot.autoconfigure.SpringBootApplication;
import org.springframework.boot.context.properties.EnableConfigurationProperties;

@SpringBootApplication
@EnableConfigurationProperties(JwtProperties.class)
public class MyMovieGatewayApplication {

    public static void main(String[] args) {
        SpringApplication.run(MyMovieGatewayApplication.class, args);
    }
}

