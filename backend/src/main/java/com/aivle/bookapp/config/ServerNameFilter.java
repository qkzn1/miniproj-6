package com.aivle.bookapp.config;

import jakarta.servlet.FilterChain;
import jakarta.servlet.ServletException;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import org.springframework.stereotype.Component;
import org.springframework.web.filter.OncePerRequestFilter;

import java.io.IOException;
import java.net.InetAddress;
import java.net.UnknownHostException;
import java.nio.file.Files;
import java.nio.file.Path;

// 모든 API 응답에 응답한 서버의 호스트 이름을 헤더로 추가 (ALB 분산 확인용)
@Component
public class ServerNameFilter extends OncePerRequestFilter {

    public static final String HEADER_NAME = "X-Bookworm-Server";

    private final String serverName = resolveServerName();

    @Override
    protected void doFilterInternal(
            HttpServletRequest request,
            HttpServletResponse response,
            FilterChain filterChain) throws ServletException, IOException {

        response.setHeader(HEADER_NAME, serverName);
        filterChain.doFilter(request, response);
    }

    // 예: ip-10-12-2-14.ap-northeast-2.compute.internal -> ip-10-12-2-14
    private static String resolveServerName() {
        return readHostName().trim().split("\\.")[0];
    }

    // 이름을 알 수 없어도 앱은 정상 기동해야 하므로 예외 대신 기본값 사용
    private static String readHostName() {
        try {
            // Linux(EC2): DNS 설정과 관계없이 OS의 호스트 이름을 읽음
            return Files.readString(Path.of("/proc/sys/kernel/hostname"));
        } catch (IOException notLinux) {
            try {
                return InetAddress.getLocalHost().getHostName();
            } catch (UnknownHostException e) {
                return "unknown";
            }
        }
    }
}
