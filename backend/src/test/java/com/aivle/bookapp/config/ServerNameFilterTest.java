package com.aivle.bookapp.config;

import org.junit.jupiter.api.Test;
import org.springframework.mock.web.MockFilterChain;
import org.springframework.mock.web.MockHttpServletRequest;
import org.springframework.mock.web.MockHttpServletResponse;

import static org.assertj.core.api.Assertions.assertThat;

class ServerNameFilterTest {

    @Test
    void 응답에_도메인을_뺀_서버_이름_헤더를_추가한다() throws Exception {
        MockHttpServletRequest request = new MockHttpServletRequest("GET", "/books");
        MockHttpServletResponse response = new MockHttpServletResponse();
        MockFilterChain chain = new MockFilterChain();

        new ServerNameFilter().doFilter(request, response, chain);

        assertThat(response.getHeader(ServerNameFilter.HEADER_NAME))
                .isNotBlank()
                .doesNotContain(".");
        assertThat(chain.getRequest()).isSameAs(request);
    }
}
